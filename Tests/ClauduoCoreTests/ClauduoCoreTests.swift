import Foundation
import Testing
@testable import ClauduoCore

private let home = "/Users/test"

@Suite struct AccountListTests {
    @Test func firstRunKeepsTheExistingLogin() {
        let list = AccountList.initial()
        #expect(list.accounts.count == 1)
        #expect(list.active?.usesDefaultFolder == true)
        #expect(list.active?.folderPath(home: home) == "/Users/test/.claude")
    }

    @Test func addGivesEachAccountItsOwnFolder() throws {
        var list = AccountList.initial()
        let office = try list.add(name: "  Office Work ", home: home)
        #expect(office.name == "Office Work")
        #expect(office.configDir == "/Users/test/.claude-office-work")
        #expect(list.activeID != office.id)
    }

    @Test func folderClashGetsASuffix() throws {
        var list = AccountList.initial()
        try list.add(name: "Office", home: home)
        let second = try list.add(name: "office!", home: home)
        #expect(second.configDir == "/Users/test/.claude-office-2")
    }

    @Test func nonLatinNamesStillGetAFolder() throws {
        var list = AccountList.initial()
        let account = try list.add(name: "দপ্তর", home: home)
        #expect(account.configDir == "/Users/test/.claude-account")
    }

    @Test func rejectsEmptyAndDuplicateNames() throws {
        var list = AccountList.initial()
        #expect(throws: AccountError.emptyName) { try list.add(name: "   ", home: home) }
        #expect(throws: AccountError.duplicateName("default")) { try list.add(name: "default", home: home) }
    }

    @Test func rejectsAFolderAnotherAccountUses() throws {
        var list = AccountList.initial()
        #expect(throws: AccountError.duplicateFolder("/Users/test/.claude")) {
            try list.add(name: "Again", configDir: "/Users/test/.claude", home: home)
        }
    }

    @Test func renameChecksNamesButAllowsSameName() throws {
        var list = AccountList.initial()
        let office = try list.add(name: "Office", home: home)
        try list.rename(office.id, to: "office")
        #expect(list.accounts[1].name == "office")
        #expect(throws: AccountError.duplicateName("Default")) { try list.rename(office.id, to: "Default") }
        #expect(throws: AccountError.notFound) { try list.rename(UUID(), to: "x") }
    }

    @Test func removingTheActiveAccountMovesActiveToTheNextOne() throws {
        var list = AccountList.initial()
        let office = try list.add(name: "Office", home: home)
        try list.remove(list.activeID!)
        #expect(list.activeID == office.id)
        try list.remove(office.id)
        #expect(list.activeID == nil)
        #expect(throws: AccountError.notFound) { try list.remove(office.id) }
    }

    @Test func addingToAnEmptyListMakesItActive() throws {
        var list = AccountList(accounts: [], activeID: nil)
        let account = try list.add(name: "Personal", home: home)
        #expect(list.activeID == account.id)
    }

    @Test func setActiveNeedsAKnownAccount() throws {
        var list = AccountList.initial()
        let office = try list.add(name: "Office", home: home)
        try list.setActive(office.id)
        #expect(list.active == office)
        #expect(throws: AccountError.notFound) { try list.setActive(UUID()) }
    }
}

@Suite struct AccountStoreTests {
    private func tempURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("clauduo-\(UUID())/accounts.json")
    }

    @Test func missingFileIsAFirstRun() throws {
        #expect(try AccountStore(url: tempURL()).load().accounts.count == 1)
    }

    @Test func savesAndLoadsTheSameList() throws {
        let store = AccountStore(url: tempURL())
        var list = AccountList.initial()
        try list.add(name: "Office", home: home)
        try store.save(list)
        #expect(try store.load() == list)
    }

    @Test func unreadableFileIsAnErrorNotAFreshList() throws {
        let url = tempURL()
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: url)
        #expect(throws: (any Error).self) { try AccountStore(url: url).load() }
    }
}

@Suite struct ShellTests {
    let office = Account(name: "Bob's office", configDir: "/Users/test/.claude-office")
    let standard = Account(name: "Default", configDir: nil)

    @Test func quotesApostrophes() {
        #expect(Shell.quote("it's") == #"'it'\''s'"#)
    }

    @Test func activeScriptSetsOrClearsTheFolderUnlessPinned() {
        let script = Shell.activeScript(for: office)
        #expect(script.contains(#"if [ -z "${CLAUDUO_PINNED:-}" ]; then"#))
        #expect(script.contains("export CLAUDE_CONFIG_DIR='/Users/test/.claude-office'"))
        #expect(Shell.activeScript(for: standard).contains("unset CLAUDE_CONFIG_DIR"))
        #expect(Shell.activeScript(for: nil).contains("  :\nfi"))
    }

    @Test func commandsForEachKindOfAccount() {
        #expect(Shell.command(for: office) == "CLAUDE_CONFIG_DIR='/Users/test/.claude-office' claude")
        #expect(Shell.command(for: standard, arguments: ["auth", "login"]) == "env -u CLAUDE_CONFIG_DIR claude 'auth' 'login'")
    }

    @Test func terminalScriptPinsTheAccount() {
        let script = Shell.terminalScript(for: office, arguments: ["auth", "login"])
        #expect(script.hasPrefix("#!/bin/zsh\n"))
        #expect(script.contains("export CLAUDUO_PINNED=1\nexport CLAUDE_CONFIG_DIR='/Users/test/.claude-office'"))
        #expect(script.contains(#"-lic 'claude '\''auth'\'' '\''login'\'''"#))
    }
}

@Suite struct AuthStatusTests {
    @Test func signedIn() throws {
        let json = #"{"loggedIn":true,"authMethod":"claude.ai","email":"a@example.com","orgName":"Acme","subscriptionType":"max"}"#
        let status = try AuthStatus.parse(Data(json.utf8))
        #expect(status.summary == "a@example.com · Max")
    }

    @Test func signedOut() throws {
        let status = try AuthStatus.parse(Data(#"{"loggedIn":false,"authMethod":"none","loginExpiresAt":null}"#.utf8))
        #expect(status.summary == "Not signed in")
    }

    @Test func garbageIsAnError() {
        #expect(throws: (any Error).self) { try AuthStatus.parse(Data("oops".utf8)) }
    }
}

@Suite struct UsageTests {
    let now = Date(timeIntervalSince1970: 1_000_000)

    @Test func readsLimitsModelContextAndCost() throws {
        let json = #"""
        {"model":{"display_name":"Opus"},"context_window":{"used_percentage":8},"cost":{"total_cost_usd":0.5},
         "rate_limits":{"five_hour":{"used_percentage":23.5,"resets_at":1000600},"seven_day":{"used_percentage":41.2,"resets_at":1500000}}}
        """#
        let usage = try Usage.parse(Data(json.utf8), updatedAt: now, now: now)
        #expect(usage.fiveHour == Usage.Window(usedPercent: 23.5, resetsAt: Date(timeIntervalSince1970: 1_000_600)))
        #expect(usage.sevenDay?.usedPercent == 41.2)
        #expect(usage.model == "Opus")
        #expect(usage.contextPercent == 8)
        #expect(usage.sessionCostUSD == 0.5)
    }

    @Test func dropsWindowsThatAlreadyReset() throws {
        let json = #"{"rate_limits":{"five_hour":{"used_percentage":90,"resets_at":999999}}}"#
        #expect(try Usage.parse(Data(json.utf8), updatedAt: now, now: now).fiveHour == nil)
    }

    @Test func noRateLimitsIsFine() throws {
        let usage = try Usage.parse(Data("{}".utf8), updatedAt: now, now: now)
        #expect(usage.fiveHour == nil && usage.sevenDay == nil && usage.model == nil)
    }
}

@Suite struct StatusLineTapTests {
    let tap = "/Users/test/.config/clauduo/statusline-tap.sh"

    @Test func wrapsAnExistingStatusLineAndRestoresIt() {
        let settings: [String: Any] = ["model": "opus", "statusLine": ["type": "command", "command": "bash ~/it's.sh", "padding": 2]]
        let installed = StatusLineTap.install(into: settings, tapPath: tap)
        let line = installed["statusLine"] as! [String: Any]
        #expect(line["command"] as? String == #"CLAUDUO_NEXT='bash ~/it'\''s.sh' /bin/sh '/Users/test/.config/clauduo/statusline-tap.sh'"#)
        #expect(line["padding"] as? Int == 2)
        #expect(installed["model"] as? String == "opus")
        #expect(StatusLineTap.isInstalled(in: installed, tapPath: tap))

        let again = StatusLineTap.install(into: installed, tapPath: tap)
        #expect((again["statusLine"] as! [String: Any])["command"] as? String == line["command"] as? String)

        let restored = StatusLineTap.uninstall(from: installed, tapPath: tap)
        #expect((restored["statusLine"] as! [String: Any])["command"] as? String == "bash ~/it's.sh")
        #expect(!StatusLineTap.isInstalled(in: restored, tapPath: tap))
    }

    @Test func addsAndRemovesAStatusLineWhenThereWasNone() {
        let installed = StatusLineTap.install(into: [:], tapPath: tap)
        #expect((installed["statusLine"] as! [String: Any])["command"] as? String == "/bin/sh '\(tap)'")
        #expect(StatusLineTap.uninstall(from: installed, tapPath: tap)["statusLine"] == nil)
    }

    @Test func leavesOtherSettingsAloneOnUninstall() {
        let settings: [String: Any] = ["statusLine": ["type": "command", "command": "mine.sh"]]
        let result = StatusLineTap.uninstall(from: settings, tapPath: tap)
        #expect((result["statusLine"] as! [String: Any])["command"] as? String == "mine.sh")
    }

    @Test func scriptSavesTheDataAndRunsTheNextCommand() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("clauduo-tap-\(UUID())")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let script = dir.appendingPathComponent("tap.sh")
        try StatusLineTap.script.write(to: script, atomically: true, encoding: .utf8)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = ["-c", StatusLineTap.command(tapPath: script.path, next: "cat; echo ' seen'")]
        process.environment = ["CLAUDE_CONFIG_DIR": dir.path, "HOME": dir.path, "PATH": "/usr/bin:/bin"]
        let input = Pipe(), output = Pipe()
        process.standardInput = input
        process.standardOutput = output
        try process.run()
        input.fileHandleForWriting.write(Data(#"{"a":1}"#.utf8))
        try input.fileHandleForWriting.close()
        process.waitUntilExit()

        #expect(String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self) == "{\"a\":1} seen\n")
        let saved = try String(contentsOf: dir.appendingPathComponent(StatusLineTap.usageFileName), encoding: .utf8)
        #expect(saved == #"{"a":1}"#)
    }
}

@Suite struct UsageLabelTests {
    let reset = Date(timeIntervalSince1970: 2_000_000)
    func usage(_ five: Double?, _ week: Double?) -> Usage {
        Usage(fiveHour: five.map { .init(usedPercent: $0, resetsAt: reset) },
              sevenDay: week.map { .init(usedPercent: $0, resetsAt: reset) },
              model: nil, contextPercent: nil, sessionCostUSD: nil, updatedAt: reset)
    }
    func time(_: Date) -> String { "14:00" }

    @Test func showsBothWindows() {
        #expect(UsageLabel.compact(usage(23.4, 40), resetText: time) == "5h 23% · W 40%")
    }

    @Test func showsWhicheverWindowIsKnown() {
        #expect(UsageLabel.compact(usage(nil, 39.6), resetText: time) == "W 40%")
        #expect(UsageLabel.highest(usage(nil, 39.6)) == "40%")
    }

    @Test func addsTheResetTimeWhenNearlyUsedUp() {
        #expect(UsageLabel.compact(usage(92, 40), resetText: time) == "5h 92% ↻14:00 · W 40%")
        #expect(UsageLabel.isCritical(usage(92, 40)))
        #expect(!UsageLabel.isCritical(usage(79, 40)))
    }

    @Test func nothingKnownMeansNoLabel() {
        #expect(UsageLabel.compact(nil, resetText: time) == nil)
        #expect(UsageLabel.compact(usage(nil, nil), resetText: time) == nil)
        #expect(UsageLabel.highest(usage(nil, nil)) == nil)
    }

    @Test func highestPicksTheFullerWindow() {
        #expect(UsageLabel.highest(usage(85, 40)) == "85%")
    }
}
