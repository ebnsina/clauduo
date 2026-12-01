import Foundation

/// Plan limits and session info for one account, from the last status line data Claude Code sent.
public struct Usage: Equatable, Sendable {
    public struct Window: Equatable, Sendable {
        public let usedPercent: Double
        public let resetsAt: Date?
    }

    public let fiveHour: Window?
    public let sevenDay: Window?
    public let model: String?
    public let contextPercent: Double?
    public let sessionCostUSD: Double?
    public let updatedAt: Date

    /// Parses the JSON Claude Code passes to a status line command. Windows already past their reset are dropped.
    public static func parse(_ data: Data, updatedAt: Date, now: Date = Date()) throws -> Usage {
        let raw = try JSONDecoder().decode(Raw.self, from: data)
        func window(_ w: Raw.Window?) -> Window? {
            guard let w, let used = w.used_percentage else { return nil }
            let resets = w.resets_at.map { Date(timeIntervalSince1970: $0) }
            if let resets, resets <= now { return nil }
            return Window(usedPercent: used, resetsAt: resets)
        }
        return Usage(
            fiveHour: window(raw.rate_limits?.five_hour),
            sevenDay: window(raw.rate_limits?.seven_day),
            model: raw.model?.display_name,
            contextPercent: raw.context_window?.used_percentage,
            sessionCostUSD: raw.cost?.total_cost_usd,
            updatedAt: updatedAt
        )
    }

    private struct Raw: Decodable {
        struct Window: Decodable { let used_percentage: Double?; let resets_at: Double? }
        struct Limits: Decodable { let five_hour: Window?; let seven_day: Window? }
        struct Model: Decodable { let display_name: String? }
        struct Context: Decodable { let used_percentage: Double? }
        struct Cost: Decodable { let total_cost_usd: Double? }
        let rate_limits: Limits?
        let model: Model?
        let context_window: Context?
        let cost: Cost?
    }
}

/// Puts Clauduo's tap in front of an account's status line and takes it out again, keeping the user's own command.
public enum StatusLineTap {
    public static let usageFileName = ".clauduo-usage.json"
    public static let scriptRelativePath = ".config/clauduo/statusline-tap.sh"
    private static let nextVariable = "CLAUDUO_NEXT"

    /// Saves the status line JSON next to the account's settings, then runs the user's own status line, if any.
    public static let script = """
    #!/bin/sh
    # Clauduo: saves Claude Code's status line data so the menu bar can show plan usage, then runs your own status line.
    input=$(cat)
    dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
    tmp="$dir/\(usageFileName).$$"
    printf '%s' "$input" > "$tmp" && mv -f "$tmp" "$dir/\(usageFileName)"
    [ -n "${\(nextVariable):-}" ] && printf '%s' "$input" | sh -c "$\(nextVariable)"
    exit 0

    """

    public static func command(tapPath: String, next: String?) -> String {
        let run = "/bin/sh \(Shell.quote(tapPath))"  // via sh, so the script needs no execute bit
        guard let next, !next.isEmpty else { return run }
        return "\(nextVariable)=\(Shell.quote(next)) \(run)"
    }

    public static func isInstalled(in settings: [String: Any], tapPath: String) -> Bool {
        ((settings["statusLine"] as? [String: Any])?["command"] as? String)?.hasSuffix(command(tapPath: tapPath, next: nil)) ?? false
    }

    public static func install(into settings: [String: Any], tapPath: String) -> [String: Any] {
        guard !isInstalled(in: settings, tapPath: tapPath) else { return settings }
        var result = settings
        var line = settings["statusLine"] as? [String: Any] ?? ["type": "command"]
        let original = line["type"] as? String == "command" ? line["command"] as? String : nil
        line["type"] = "command"
        line["command"] = command(tapPath: tapPath, next: original)
        result["statusLine"] = line
        return result
    }

    public static func uninstall(from settings: [String: Any], tapPath: String) -> [String: Any] {
        guard isInstalled(in: settings, tapPath: tapPath),
              var line = settings["statusLine"] as? [String: Any],
              let command = line["command"] as? String else { return settings }
        var result = settings
        if let original = originalCommand(from: command, tapPath: tapPath) {
            line["command"] = original
            result["statusLine"] = line
        } else {
            result["statusLine"] = nil
        }
        return result
    }

    private static func originalCommand(from installed: String, tapPath: String) -> String? {
        let prefix = "\(nextVariable)="
        let suffix = " " + command(tapPath: tapPath, next: nil)
        guard installed.hasPrefix(prefix), installed.hasSuffix(suffix) else { return nil }
        let quoted = installed.dropFirst(prefix.count).dropLast(suffix.count)
        guard quoted.count >= 2, quoted.hasPrefix("'"), quoted.hasSuffix("'") else { return nil }
        return String(quoted.dropFirst().dropLast()).replacingOccurrences(of: #"'\''"#, with: "'")
    }
}

/// The short usage text for the menu bar and the notch.
public enum UsageLabel {
    /// At or above this share of a limit, the label turns urgent and shows when the window resets.
    public static let criticalPercent = 80.0

    /// "5h 23% · W 40%", with the reset time added to a window that is nearly used up: "5h 92% ↻14:00".
    /// nil when no limit is known, so the caller can show the account name instead.
    public static func compact(_ usage: Usage?, resetText: (Date) -> String) -> String? {
        guard let usage else { return nil }
        let parts = [("5h", usage.fiveHour), ("W", usage.sevenDay)].compactMap { title, window -> String? in
            guard let window else { return nil }
            var text = "\(title) \(Int(window.usedPercent.rounded()))%"
            if window.usedPercent >= criticalPercent, let reset = window.resetsAt { text += " ↻" + resetText(reset) }
            return text
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// The highest of the known limits, for tight spaces like the notch: "40%".
    public static func highest(_ usage: Usage?) -> String? {
        let values = [usage?.fiveHour, usage?.sevenDay].compactMap { $0?.usedPercent }
        return values.max().map { "\(Int($0.rounded()))%" }
    }

    public static func isCritical(_ usage: Usage?) -> Bool {
        [usage?.fiveHour, usage?.sevenDay].contains { ($0?.usedPercent ?? 0) >= criticalPercent }
    }
}
