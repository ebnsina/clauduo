import AppKit
import ClauduoCore
import Observation
import ServiceManagement

enum DisplayMode: String, CaseIterable, Identifiable {
    case menuBar, notch
    var id: String { rawValue }
    var title: String { self == .menuBar ? "Menu bar" : "Notch" }
}

enum AccountStatus: Equatable {
    case checking
    case ready(AuthStatus)
    case failed(String)
}

/// App state and every action the panel can take. Account rules live in ClauduoCore's AccountList.
@MainActor @Observable
final class AppModel {
    private(set) var list = AccountList.initial()
    private(set) var statuses: [UUID: AccountStatus] = [:]
    private(set) var shellHookInstalled = false
    private(set) var launchAtLogin = SMAppService.mainApp.status == .enabled
    private(set) var usage: [UUID: Usage] = [:]
    private(set) var tracksUsage = UserDefaults.standard.bool(forKey: Keys.tracksUsage)
    var errorMessage: String?
    var displayMode: DisplayMode {
        didSet {
            UserDefaults.standard.set(displayMode.rawValue, forKey: Keys.displayMode)
            onDisplayModeChange?()
        }
    }

    @ObservationIgnored var onDisplayModeChange: (() -> Void)?
    @ObservationIgnored var onActiveChange: (() -> Void)?
    @ObservationIgnored private var claudePath: String?
    @ObservationIgnored private var storeUnreadable = false

    let home = FileManager.default.homeDirectoryForCurrentUser.path
    @ObservationIgnored private let store = AccountStore(url: FileManager.default
        .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("Clauduo/accounts.json"))

    private enum Keys {
        static let displayMode = "displayMode"
        static let tracksUsage = "tracksUsage"
    }

    private var activeScriptURL: URL { URL(fileURLWithPath: home).appendingPathComponent(Shell.activeScriptRelativePath) }
    private var tapURL: URL { URL(fileURLWithPath: home).appendingPathComponent(StatusLineTap.scriptRelativePath) }
    private var zshrcURL: URL { URL(fileURLWithPath: home).appendingPathComponent(".zshrc") }

    init() {
        displayMode = UserDefaults.standard.string(forKey: Keys.displayMode).flatMap(DisplayMode.init) ?? .menuBar
        do {
            list = try store.load()
            try writeActiveScript(list)
        } catch {
            storeUnreadable = true
            errorMessage = "Couldn't read \(store.url.path): \(error.localizedDescription). Fix or delete that file, then reopen Clauduo."
            NSLog("Clauduo: load failed: \(error)")
        }
        shellHookInstalled = (try? String(contentsOf: zshrcURL, encoding: .utf8))?.contains(Shell.hookLine) ?? false
    }

    // MARK: Accounts

    func add(name: String) -> Account? {
        var added: Account?
        mutate { added = try $0.add(name: name, home: home) }
        guard let added else { return nil }
        if tracksUsage {
            do { try setTap(true, for: added) } catch { report(error, "Couldn't turn on usage for \(added.name)") }
        }
        Task { await refresh(added) }
        return added
    }

    func rename(_ account: Account, to name: String) -> Bool {
        mutate { try $0.rename(account.id, to: name) }
    }

    func makeActive(_ account: Account) {
        mutate { try $0.setActive(account.id) }
    }

    /// Optionally signs the account out and moves its folder to the Trash before forgetting it.
    func remove(_ account: Account, deleteFolder: Bool) async {
        if !deleteFolder || account.configDir == nil, tracksUsage {
            // The folder stays, so give its status line back.
            do { try setTap(false, for: account) } catch { report(error, "Couldn't restore \(account.name)'s status line"); return }
        }
        if deleteFolder, let dir = account.configDir {
            do {
                try await ClaudeCLI.signOut(claude: claude(), account: account)
                try FileManager.default.trashItem(at: URL(fileURLWithPath: dir), resultingItemURL: nil)
            } catch CocoaError.fileNoSuchFile {
                // Never signed in, so there is no folder to remove.
            } catch {
                report(error, "Couldn't remove \(account.name)")
                return
            }
        }
        mutate { try $0.remove(account.id) }
        statuses[account.id] = nil
        usage[account.id] = nil
    }

    // MARK: Claude Code

    func refreshAll() {
        claudePath = nil  // re-locate in case Claude Code was installed or moved
        for account in list.accounts { Task { await refresh(account) } }
    }

    func refresh(_ account: Account) async {
        statuses[account.id] = .checking
        do {
            statuses[account.id] = .ready(try await ClaudeCLI.authStatus(claude: claude(), account: account))
        } catch {
            NSLog("Clauduo: status for \(account.name) failed: \(error)")
            statuses[account.id] = .failed(error.localizedDescription)
        }
    }

    func open(_ account: Account) { runInTerminal(account, []) }
    func signIn(_ account: Account) { runInTerminal(account, ["auth", "login"]) }

    func signOut(_ account: Account) async {
        do {
            try await ClaudeCLI.signOut(claude: claude(), account: account)
        } catch {
            report(error, "Couldn't sign out of \(account.name)")
        }
        await refresh(account)
    }

    func copyCommand(_ account: Account) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(Shell.command(for: account), forType: .string)
    }

    func revealFolder(_ account: Account) {
        let url = URL(fileURLWithPath: account.folderPath(home: home))
        if FileManager.default.fileExists(atPath: url.path) {
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else {
            errorMessage = "\(account.name) has no folder yet. It's created when you sign in."
        }
    }

    // MARK: Usage

    /// Reads the status line data each account's tap last saved. Cheap: one small file per account.
    func reloadUsage() {
        guard tracksUsage else { usage = [:]; return }
        var next: [UUID: Usage] = [:]
        for account in list.accounts {
            let url = URL(fileURLWithPath: account.folderPath(home: home)).appendingPathComponent(StatusLineTap.usageFileName)
            guard let data = try? Data(contentsOf: url) else { continue }  // no session since tracking began
            let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? Date()
            do {
                next[account.id] = try Usage.parse(data, updatedAt: modified)
            } catch {
                NSLog("Clauduo: unreadable usage for \(account.name): \(error)")
            }
        }
        if next != usage {
            usage = next
            onActiveChange?()
        }
    }

    /// Adds or removes the tap in every account's status line. Stops at the first account that fails.
    func setTracksUsage(_ enabled: Bool) {
        do {
            if enabled {
                try FileManager.default.createDirectory(at: tapURL.deletingLastPathComponent(), withIntermediateDirectories: true)
                try StatusLineTap.script.write(to: tapURL, atomically: true, encoding: .utf8)
            }
            for account in list.accounts { try setTap(enabled, for: account) }
            tracksUsage = enabled
            UserDefaults.standard.set(enabled, forKey: Keys.tracksUsage)
        } catch {
            report(error, enabled ? "Couldn't turn on usage" : "Couldn't turn off usage")
        }
        reloadUsage()
        onActiveChange?()
    }

    private func setTap(_ enabled: Bool, for account: Account) throws {
        // Follow a symlinked settings.json (dotfiles repos) instead of replacing the link.
        let url = URL(fileURLWithPath: account.folderPath(home: home)).appendingPathComponent("settings.json").resolvingSymlinksInPath()
        var settings: [String: Any] = [:]
        if FileManager.default.fileExists(atPath: url.path) {
            guard let parsed = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any] else {
                throw CLIError.failed("\(url.path) isn't a JSON object, so Clauduo left it alone.")
            }
            settings = parsed
        } else if !enabled {
            return
        }
        let updated = enabled ? StatusLineTap.install(into: settings, tapPath: tapURL.path)
                              : StatusLineTap.uninstall(from: settings, tapPath: tapURL.path)
        guard !NSDictionary(dictionary: updated).isEqual(to: settings) || !FileManager.default.fileExists(atPath: url.path) else { return }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONSerialization.data(withJSONObject: updated, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes])
        try data.write(to: url, options: .atomic)
    }

    // MARK: Settings

    func installShellHook() {
        do {
            let existing = (try? String(contentsOf: zshrcURL, encoding: .utf8)) ?? ""
            if !existing.contains(Shell.hookLine) {
                let block = "\n# Clauduo: Claude Code account for new shells\n\(Shell.hookLine)\n"
                let handle = try FileHandle(forWritingTo: zshrcURL.ensuringFileExists())
                defer { try? handle.close() }
                try handle.seekToEnd()
                try handle.write(contentsOf: Data(block.utf8))
            }
            shellHookInstalled = true
        } catch {
            report(error, "Couldn't update ~/.zshrc")
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            report(error, "Couldn't change Open at login (it only works for the installed app)")
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    // MARK: Helpers

    @discardableResult
    private func mutate(_ change: (inout AccountList) throws -> Void) -> Bool {
        guard !storeUnreadable else { return false }  // never overwrite a file we couldn't read
        var updated = list
        do {
            try change(&updated)
            try store.save(updated)
            try writeActiveScript(updated)
        } catch {
            report(error, nil)
            return false
        }
        let activeChanged = updated.active != list.active
        list = updated
        errorMessage = nil
        if activeChanged { onActiveChange?() }
        return true
    }

    private func writeActiveScript(_ list: AccountList) throws {
        try FileManager.default.createDirectory(at: activeScriptURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Shell.activeScript(for: list.active).write(to: activeScriptURL, atomically: true, encoding: .utf8)
    }

    private func claude() async throws -> String {
        if let claudePath { return claudePath }
        let path = try await ClaudeCLI.locate()
        claudePath = path
        return path
    }

    private func runInTerminal(_ account: Account, _ arguments: [String]) {
        do { try ClaudeCLI.openInTerminal(account, arguments: arguments) } catch { report(error, nil) }
    }

    private func report(_ error: Error, _ context: String?) {
        NSLog("Clauduo: \(context ?? "error"): \(error)")
        errorMessage = [context, error.localizedDescription].compactMap { $0 }.joined(separator: ": ")
    }
}

private extension URL {
    func ensuringFileExists() throws -> URL {
        if !FileManager.default.fileExists(atPath: path) { try Data().write(to: self) }
        return self
    }
}
