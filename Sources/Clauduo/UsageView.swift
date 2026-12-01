import ClauduoCore
import SwiftUI

/// Plan limits and the last session's details for one account.
struct UsageView: View {
    let usage: Usage?

    var body: some View {
        if let usage {
            VStack(alignment: .leading, spacing: 4) {
                if usage.fiveHour == nil, usage.sevenDay == nil {
                    Text("Plan limits show after the first reply (Pro, Max and Team plans).").font(.caption2).foregroundStyle(.secondary)
                }
                if let window = usage.fiveHour { LimitBar(title: "5-hour", window: window, resetStyle: .time) }
                if let window = usage.sevenDay { LimitBar(title: "Weekly", window: window, resetStyle: .dayAndTime) }
                Text(sessionLine(usage)).font(.caption2).foregroundStyle(.tertiary).lineLimit(1)
            }
        } else {
            Text("Usage shows after this account's next Claude Code reply.")
                .font(.caption2).foregroundStyle(.tertiary)
        }
    }

    private func sessionLine(_ usage: Usage) -> String {
        let parts: [String?] = [
            usage.model,
            usage.contextPercent.map { "context \(Int($0.rounded()))%" },
            usage.sessionCostUSD.map { $0.formatted(.currency(code: "USD")) },
            "updated " + usage.updatedAt.formatted(.relative(presentation: .named)),
        ]
        return parts.compactMap { $0 }.joined(separator: " · ")
    }
}

private struct LimitBar: View {
    enum ResetStyle { case time, dayAndTime }

    let title: String
    let window: Usage.Window
    let resetStyle: ResetStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(title)
                Spacer()
                Text(window.usedPercent / 100, format: .percent.precision(.fractionLength(0))).monospacedDigit()
                if let reset = window.resetsAt { Text("· resets \(resetText(reset))").foregroundStyle(.tertiary) }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
            ProgressView(value: min(max(window.usedPercent, 0), 100), total: 100)
                .progressViewStyle(.linear)
                .tint(window.usedPercent >= 80 ? .red : .primary)
                .controlSize(.mini)
        }
    }

    private func resetText(_ date: Date) -> String {
        switch resetStyle {
        case .time: date.formatted(date: .omitted, time: .shortened)
        case .dayAndTime: date.formatted(.dateTime.weekday(.abbreviated).hour().minute())
        }
    }
}
