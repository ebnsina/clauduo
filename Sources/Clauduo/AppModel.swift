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

    private enum Keys { static let displayMode = "displayMode" }

    private var activeScriptURL: URL { URL(fileURLWithPath: home).appendingPathComponent(Shell.activeScriptRelativePath) }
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
        if let added { Task { await refresh(added) } }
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
