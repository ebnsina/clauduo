import AppKit
import ClauduoCore

enum CLIError: LocalizedError {
    case notInstalled
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .notInstalled: "Claude Code isn't installed. Install it from claude.com/code, then press Refresh."
        case .failed(let message): message
        }
    }
}

/// Runs the `claude` command as a given account, in the background or in a Terminal window.
enum ClaudeCLI {
    /// Apps opened from Finder don't get the shell's PATH, so ask a login shell where `claude` is.
    static func locate() async throws -> String {
        let shell = ProcessInfo.processInfo.environment["SHELL"] ?? "/bin/zsh"
        let result = try await run(shell, ["-lic", "command -v claude"], environment: ProcessInfo.processInfo.environment)
        let path = String(decoding: result.stdout, as: UTF8.self)
            .split(separator: "\n").last { $0.hasPrefix("/") }
            .map(String.init)
        guard let path, FileManager.default.isExecutableFile(atPath: path) else { throw CLIError.notInstalled }
        return path
    }

    static func authStatus(claude: String, account: Account) async throws -> AuthStatus {
        // `claude auth status` exits 1 when signed out but still prints the JSON.
        let result = try await run(claude, ["auth", "status", "--json"], environment: environment(for: account))
        do {
            return try AuthStatus.parse(result.stdout)
        } catch {
            throw CLIError.failed(result.errorText ?? "Claude Code returned an unexpected status.")
        }
    }

    static func signOut(claude: String, account: Account) async throws {
        let result = try await run(claude, ["auth", "logout"], environment: environment(for: account))
        guard result.status == 0 else { throw CLIError.failed(result.errorText ?? "Sign out failed.") }
    }

    /// Opens a Terminal window (or whatever app opens .command files) running Claude Code as the account.
    static func openInTerminal(_ account: Account, arguments: [String] = []) throws {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("Clauduo")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent("claude-\(UUID().uuidString.prefix(8)).command")
        try Shell.terminalScript(for: account, arguments: arguments).write(to: file, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: file.path)
        guard NSWorkspace.shared.open(file) else {
            try? FileManager.default.removeItem(at: file)
            throw CLIError.failed("Couldn't open a terminal window.")
        }
    }

    private static func environment(for account: Account) -> [String: String] {
        var env = ProcessInfo.processInfo.environment
        env["CLAUDE_CONFIG_DIR"] = account.configDir
        return env
    }

    private struct Result {
        let status: Int32
        let stdout: Data
        let stderr: Data
        var errorText: String? {
            let text = String(decoding: stderr, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : text
        }
    }

    private static func run(_ path: String, _ arguments: [String], environment: [String: String]) async throws -> Result {
        try await Task.detached {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: path)
            process.arguments = arguments
            process.environment = environment
            process.standardInput = FileHandle.nullDevice
            let out = Pipe(), err = Pipe()
            process.standardOutput = out
            process.standardError = err
            try process.run()
            let stdout = out.fileHandleForReading.readDataToEndOfFile()
            let stderr = err.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            return Result(status: process.terminationStatus, stdout: stdout, stderr: stderr)
        }.value
    }
}
