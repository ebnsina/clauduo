import ClauduoCore
import SwiftUI

/// The panel shown from the menu bar or the notch.
struct PanelView: View {
    @Bindable var model: AppModel
    @State private var adding = false
    @State private var newName = ""
    @State private var showSettings = false
    @AppStorage("usagePromptDismissed") private var usagePromptDismissed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Divider()
            if let message = model.errorMessage { errorBanner(message) }
            VStack(spacing: 2) {
                ForEach(model.list.accounts) { account in
                    AccountRow(model: model, account: account)
                }
                if model.list.accounts.isEmpty {
                    Text("No accounts yet. Add one to get started.")
                        .font(.callout).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity).padding(.vertical, 16)
                }
            }
            .padding(6)
            if !model.tracksUsage && !usagePromptDismissed {
                Divider()
                usagePrompt
            }
            Divider()
            if adding { addForm } else { footer }
            if showSettings {
                Divider()
                SettingsView(model: model)
            }
        }
        .frame(width: 360)
    }

    private var header: some View {
        HStack {
            Text("Claude accounts").font(.headline)
            Spacer()
            Button { model.refreshAll() } label: { Image(systemName: "arrow.clockwise") }
                .help("Check sign-in status again")
            Button { showSettings.toggle() } label: { Image(systemName: "gearshape") }
                .help("Settings")
        }
        .buttonStyle(.borderless)
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle").foregroundStyle(.secondary)
            Text(message).font(.callout).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button { model.errorMessage = nil } label: { Image(systemName: "xmark") }
                .buttonStyle(.borderless).help("Dismiss")
        }
        .padding(10)
        .background(.quaternary)
    }

    /// Usage changes each account's status line setting, so it's offered here rather than switched on silently.
    private var usagePrompt: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("See plan usage here", systemImage: "chart.bar").font(.callout).fontWeight(.medium)
            Text("5-hour and weekly limits for each account, and the active one's usage in the menu bar. Your own Claude Code status line keeps working.")
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button("Not now") { usagePromptDismissed = true }
                Button("Turn on") { model.setTracksUsage(true) }.keyboardShortcut(.defaultAction)
            }
            .controlSize(.small)
        }
        .padding(12)
    }

    private var addForm: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Name, e.g. Office or Personal", text: $newName)
                .textFieldStyle(.roundedBorder)
                .onSubmit(submitAdd)
            Text("Gets its own folder, ~/.claude-\(AccountList.slug(newName)), so its login stays separate.")
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Spacer()
                Button("Cancel") { adding = false; newName = "" }
                    .keyboardShortcut(.cancelAction)
                Button("Add and sign in", action: submitAdd)
                    .keyboardShortcut(.defaultAction)
                    .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(12)
    }

    private var footer: some View {
        HStack {
            Button { adding = true } label: { Label("Add account", systemImage: "plus") }
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }
        }
        .buttonStyle(.borderless)
        .padding(.horizontal, 12).padding(.vertical, 10)
    }

    private func submitAdd() {
        guard let account = model.add(name: newName) else { return }
        model.signIn(account)
        adding = false
        newName = ""
    }
}

private struct AccountRow: View {
    let model: AppModel
    let account: Account
    @State private var renaming = false
    @State private var draftName = ""
    @State private var confirmingRemove = false
    @State private var deleteFolder = false
    @State private var hovering = false

    private var isActive: Bool { model.list.activeID == account.id }
    private var status: AccountStatus? { model.statuses[account.id] }
    private var signedIn: Bool { if case .ready(let s) = status { s.loggedIn } else { false } }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                avatar
                details
                Spacer(minLength: 4)
                actions
            }
            if confirmingRemove { removeConfirmation }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 6).fill(hovering ? Color.primary.opacity(0.06) : .clear))
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .onTapGesture { if !renaming { model.makeActive(account) } }
        .help(isActive ? "New shells use this account" : "Click to use this account in new shells")
    }

    private var avatar: some View {
        Text(String(account.name.prefix(1)).uppercased())
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .frame(width: 28, height: 28)
            .foregroundStyle(isActive ? Color(nsColor: .windowBackgroundColor) : .primary)
            .background(Circle().fill(isActive ? Color.primary : Color.primary.opacity(0.1)))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 2) {
            if renaming {
                TextField("Name", text: $draftName)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { if model.rename(account, to: draftName) { renaming = false } }
                    .onExitCommand { renaming = false }
            } else {
                HStack(spacing: 6) {
                    Text(account.name).fontWeight(.medium).lineLimit(1)
                    if isActive {
                        Text("ACTIVE").font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .padding(.horizontal, 4).padding(.vertical, 1)
                            .overlay(RoundedRectangle(cornerRadius: 3).stroke(.secondary))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Text(statusLine).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            if model.tracksUsage { UsageView(usage: model.usage[account.id]).padding(.vertical, 2) }
            Text(account.folderPath(home: model.home).replacingOccurrences(of: model.home, with: "~"))
                .font(.system(size: 10, design: .monospaced)).foregroundStyle(.tertiary).lineLimit(1)
        }
    }

    private var statusLine: String {
        switch status {
        case nil, .checking: "Checking…"
        case .ready(let s): s.summary
        case .failed(let message): message
        }
    }

    private var actions: some View {
        HStack(spacing: 4) {
            if signedIn {
                Button("Open") { model.open(account) }.help("Open Claude Code as \(account.name)")
            } else if case .ready = status {
                Button("Sign in") { model.signIn(account) }
            }
            Menu {
                Button("Open Claude Code") { model.open(account) }
                if !isActive { Button("Use for new shells") { model.makeActive(account) } }
                Divider()
                if signedIn {
                    Button("Sign out") { Task { await model.signOut(account) } }
                } else {
                    Button("Sign in…") { model.signIn(account) }
                }
                Button("Copy terminal command") { model.copyCommand(account) }
                Button("Show folder in Finder") { model.revealFolder(account) }
                Divider()
                Button("Rename…") { draftName = account.name; renaming = true }
                Button("Remove…") { confirmingRemove = true }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
        }
        .controlSize(.small)
    }

    private var removeConfirmation: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Remove \(account.name) from Clauduo?").font(.callout).fontWeight(.medium)
            if account.usesDefaultFolder {
                Text("Its login in ~/.claude stays as it is.").font(.caption).foregroundStyle(.secondary)
            } else {
                Toggle("Also sign out and move its folder to the Trash", isOn: $deleteFolder)
                    .font(.caption)
            }
            HStack {
                Spacer()
                Button("Cancel") { confirmingRemove = false; deleteFolder = false }
                Button("Remove", role: .destructive) {
                    Task { await model.remove(account, deleteFolder: deleteFolder) }
                }
                .keyboardShortcut(.defaultAction)
            }
            .controlSize(.small)
        }
        .padding(.leading, 38)
    }
}

private struct SettingsView: View {
    @Bindable var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Show in", selection: $model.displayMode) {
                ForEach(DisplayMode.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)

            VStack(alignment: .leading, spacing: 4) {
                Toggle("Show plan usage", isOn: Binding(get: { model.tracksUsage }, set: { model.setTracksUsage($0) }))
                Text("Reads Claude Code's status line data (5-hour and weekly limits, model, context, cost) for each account. Your own status line keeps working.")
                    .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }

            Toggle("Open at login", isOn: Binding(get: { model.launchAtLogin }, set: { model.setLaunchAtLogin($0) }))

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Terminal follows the active account")
                    Spacer()
                    if model.shellHookInstalled {
                        Label("On", systemImage: "checkmark").foregroundStyle(.secondary)
                    } else {
                        Button("Add to ~/.zshrc") { model.installShellHook() }.controlSize(.small)
                    }
                }
                Text("New terminal windows run `claude` as the account marked active.")
                    .font(.caption).foregroundStyle(.secondary)
            }

            Divider()
            AboutRow()
        }
        .padding(12)
    }
}

private struct AboutRow: View {
    private let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "dev"

    var body: some View {
        HStack(spacing: 4) {
            Text("Clauduo \(version) · Made by")
            Link("Ebn Sina", destination: URL(string: "https://github.com/ebnsina")!)
            Spacer()
            Link("Website", destination: URL(string: "https://ebnsina.github.io/clauduo/")!)
            Text("·")
            Link("Source", destination: URL(string: "https://github.com/ebnsina/clauduo")!)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }
}
