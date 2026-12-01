import Foundation

/// Shell text Clauduo writes: the "active account" file new shells source, and commands that run Claude Code as one account.
public enum Shell {
    /// Set inside terminals Clauduo opens, so the active-account file doesn't switch them to another account.
    public static let pinVariable = "CLAUDUO_PINNED"
    public static let activeScriptRelativePath = ".config/clauduo/active.sh"
    public static let hookLine = #"[ -f "$HOME/.config/clauduo/active.sh" ] && . "$HOME/.config/clauduo/active.sh""#

    public static func quote(_ value: String) -> String {
        "'" + value.replacingOccurrences(of: "'", with: #"'\''"#) + "'"
    }

    public static func activeScript(for account: Account?) -> String {
        var lines = [
            "# Written by Clauduo. Picks the Claude Code account for new shells; edit accounts in the app.",
            #"if [ -z "${\#(pinVariable):-}" ]; then"#,
        ]
        if let account {
            lines.append("  " + exportLine(for: account) + "  # \(account.name)")
        } else {
            lines.append("  :")
        }
        lines.append("fi")
        return lines.joined(separator: "\n") + "\n"
    }

    /// A one-line command to paste into any terminal.
    public static func command(for account: Account, arguments: [String] = []) -> String {
        let claude = (["claude"] + arguments.map(quote)).joined(separator: " ")
        if let dir = account.configDir { return "CLAUDE_CONFIG_DIR=\(quote(dir)) \(claude)" }
        return "env -u CLAUDE_CONFIG_DIR \(claude)"
    }

    /// A .command script: runs Claude Code as the account, then leaves a shell pinned to it.
    public static func terminalScript(for account: Account, arguments: [String] = []) -> String {
        let claude = (["claude"] + arguments.map(quote)).joined(separator: " ")
        return """
        #!/bin/zsh
        rm -f "$0"
        export \(pinVariable)=1
        \(exportLine(for: account))
        cd "$HOME"
        printf '\\033]0;Claude: %s\\007' \(quote(account.name))
        "${SHELL:-/bin/zsh}" -lic \(quote(claude))
        exec "${SHELL:-/bin/zsh}" -l

        """
    }

    private static func exportLine(for account: Account) -> String {
        if let dir = account.configDir { return "export CLAUDE_CONFIG_DIR=\(quote(dir))" }
        return "unset CLAUDE_CONFIG_DIR"
    }
}

/// The parts of `claude auth status --json` Clauduo shows.
public struct AuthStatus: Decodable, Equatable, Sendable {
    public let loggedIn: Bool
    public let email: String?
    public let orgName: String?
    public let subscriptionType: String?

    public init(loggedIn: Bool, email: String? = nil, orgName: String? = nil, subscriptionType: String? = nil) {
        self.loggedIn = loggedIn
        self.email = email
        self.orgName = orgName
        self.subscriptionType = subscriptionType
    }

    public static func parse(_ data: Data) throws -> AuthStatus {
        try JSONDecoder().decode(AuthStatus.self, from: data)
    }

    public var summary: String {
        guard loggedIn else { return "Not signed in" }
        let plan = subscriptionType.map { $0.prefix(1).uppercased() + $0.dropFirst() }
        return [email ?? "Signed in", plan].compactMap { $0 }.joined(separator: " · ")
    }
}
