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
