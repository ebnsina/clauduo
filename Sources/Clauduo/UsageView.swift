import ClauduoCore
import SwiftUI

/// One compact line of plan usage; reset times and the last session's details are in the tooltip.
struct UsageView: View {
    let usage: Usage?

    var body: some View {
        if let usage {
            HStack(spacing: 12) {
                if let window = usage.fiveHour { MiniMeter(title: "5h", window: window) }
                if let window = usage.sevenDay { MiniMeter(title: "Week", window: window) }
                if usage.fiveHour == nil, usage.sevenDay == nil {
                    Text("Limits show after the next reply").font(.caption2).foregroundStyle(.tertiary)
                }
            }
            .help(Self.details(usage))
        } else {
            Text("Usage shows after the next reply").font(.caption2).foregroundStyle(.tertiary)
        }
    }

    /// Every usage figure in plain lines, for tooltips here and in the menu bar.
    static func details(_ usage: Usage) -> String {
        var lines: [String] = []
        if let w = usage.fiveHour { lines.append("5-hour: \(percent(w)) used" + reset(w, .time)) }
        if let w = usage.sevenDay { lines.append("Weekly: \(percent(w)) used" + reset(w, .dayAndTime)) }
        let session = [
            usage.model,
            usage.contextPercent.map { "context \(Int($0.rounded()))%" },
            usage.sessionCostUSD.map { $0.formatted(.currency(code: "USD")) },
        ].compactMap { $0 }
        if !session.isEmpty { lines.append("Last session: " + session.joined(separator: " · ")) }
        lines.append("Updated " + usage.updatedAt.formatted(.relative(presentation: .named)))
        return lines.joined(separator: "\n")
    }

    private enum ResetStyle { case time, dayAndTime }

    private static func percent(_ w: Usage.Window) -> String {
        (w.usedPercent / 100).formatted(.percent.precision(.fractionLength(0)))
    }

    private static func reset(_ w: Usage.Window, _ style: ResetStyle) -> String {
        guard let date = w.resetsAt else { return "" }
        let text = switch style {
        case .time: date.formatted(date: .omitted, time: .shortened)
        case .dayAndTime: date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
        }
        return ", resets \(text)"
    }
}

private struct MiniMeter: View {
    let title: String
    let window: Usage.Window

    var body: some View {
        HStack(spacing: 5) {
            Text(title).foregroundStyle(.secondary)
            ProgressView(value: min(max(window.usedPercent, 0), 100), total: 100)
                .progressViewStyle(.linear)
                .tint(window.usedPercent >= 80 ? .red : .primary)
                .controlSize(.mini)
                .frame(width: 44)
            Text(window.usedPercent / 100, format: .percent.precision(.fractionLength(0)))
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .font(.caption2)
    }
}
