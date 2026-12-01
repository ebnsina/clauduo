import Foundation

/// One Claude Code login, kept apart from the others by its own config folder.
public struct Account: Codable, Identifiable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    /// nil means Claude Code's own default folder (~/.claude), where an existing login already lives.
    public var configDir: String?

    public init(id: UUID = UUID(), name: String, configDir: String?) {
        self.id = id
        self.name = name
        self.configDir = configDir
    }

    public var usesDefaultFolder: Bool { configDir == nil }

    public func folderPath(home: String) -> String { configDir ?? AccountList.defaultClaudeFolder(home: home) }
}

public enum AccountError: Error, Equatable, LocalizedError {
    case emptyName
    case duplicateName(String)
    case duplicateFolder(String)
    case notFound

    public var errorDescription: String? {
        switch self {
        case .emptyName: "Give the account a name."
        case .duplicateName(let name): "There is already an account called \(name)."
        case .duplicateFolder(let path): "Another account already uses \(path)."
        case .notFound: "That account no longer exists."
        }
    }
}

/// The saved accounts and which one new shells use. All rules live here; the UI only calls these.
public struct AccountList: Codable, Equatable, Sendable {
    public private(set) var accounts: [Account]
    public private(set) var activeID: UUID?

    public init(accounts: [Account], activeID: UUID?) {
        self.accounts = accounts
        self.activeID = activeID
    }

    /// First run: the login Claude Code already has becomes the first account.
    public static func initial() -> AccountList {
        let account = Account(name: "Default", configDir: nil)
        return AccountList(accounts: [account], activeID: account.id)
    }

    public static func defaultClaudeFolder(home: String) -> String { home + "/.claude" }

    public var active: Account? { accounts.first { $0.id == activeID } }

    @discardableResult
    public mutating func add(name: String, configDir: String? = nil, home: String) throws -> Account {
        let name = try validName(name, excluding: nil)
        let folder = configDir ?? uniqueFolder(for: name, home: home)
        guard !accounts.contains(where: { $0.folderPath(home: home) == folder }) else {
            throw AccountError.duplicateFolder(folder)
        }
        let account = Account(name: name, configDir: folder == Self.defaultClaudeFolder(home: home) ? nil : folder)
        accounts.append(account)
        if activeID == nil { activeID = account.id }
        return account
    }

    public mutating func rename(_ id: UUID, to newName: String) throws {
        guard let index = accounts.firstIndex(where: { $0.id == id }) else { throw AccountError.notFound }
        accounts[index].name = try validName(newName, excluding: id)
    }

    @discardableResult
    public mutating func remove(_ id: UUID) throws -> Account {
        guard let index = accounts.firstIndex(where: { $0.id == id }) else { throw AccountError.notFound }
        let removed = accounts.remove(at: index)
        if activeID == id { activeID = accounts.first?.id }
        return removed
    }

    public mutating func setActive(_ id: UUID) throws {
        guard accounts.contains(where: { $0.id == id }) else { throw AccountError.notFound }
        activeID = id
    }

    /// "Office Work" -> "office-work". Names in other scripts fall back to "account".
    public static func slug(_ name: String) -> String {
        let words = name.lowercased().split { !($0.isASCII && ($0.isLetter || $0.isNumber)) }
        return words.isEmpty ? "account" : words.joined(separator: "-")
    }

    private func validName(_ raw: String, excluding id: UUID?) throws -> String {
        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { throw AccountError.emptyName }
        let taken = accounts.contains { $0.id != id && $0.name.caseInsensitiveCompare(name) == .orderedSame }
        guard !taken else { throw AccountError.duplicateName(name) }
        return name
    }

    private func uniqueFolder(for name: String, home: String) -> String {
        let base = "\(home)/.claude-\(Self.slug(name))"
        let used = Set(accounts.map { $0.folderPath(home: home) })
        var candidate = base
        var n = 2
        while used.contains(candidate) {
            candidate = "\(base)-\(n)"
            n += 1
        }
        return candidate
    }
}

/// Reads and writes the account list as JSON.
public struct AccountStore: Sendable {
    public let url: URL

    public init(url: URL) { self.url = url }

    /// A missing file is a first run; a file that can't be read is an error, never silently replaced.
    public func load() throws -> AccountList {
        guard FileManager.default.fileExists(atPath: url.path) else { return .initial() }
        return try JSONDecoder().decode(AccountList.self, from: Data(contentsOf: url))
    }

    public func save(_ list: AccountList) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(list).write(to: url, options: .atomic)
    }
}
