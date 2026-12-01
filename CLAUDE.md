# Clauduo

macOS menu bar / notch app (Swift 6 toolchain, Swift 5 language mode, SwiftUI + AppKit, SwiftPM only, no Xcode project) that manages several Claude Code accounts via separate `CLAUDE_CONFIG_DIR` folders.

## Commands
- `swift test`: core tests. `swift build`: app. `scripts/build-app.sh <version>`: universal `.app` + zip in `dist/`.
- Release: push tag `vX.Y.Z`; `.github/workflows/release.yml` builds and attaches `Clauduo.zip`. `install.sh` downloads `releases/latest/download/Clauduo.zip`, so keep that asset name.

## Layout
- `Sources/ClauduoCore`: pure logic (AccountList rules, AccountStore JSON, Shell text, AuthStatus). All account rules go here, with tests.
- `Sources/Clauduo`: App.swift (delegate, status item/notch switch), NotchPanel, PanelView, AppModel (actions, persistence), ClaudeCLI (runs `claude`).

## Gotchas
- Apps launched from Finder lack the shell PATH: `claude` is found via `$SHELL -lic 'command -v claude'`.
- `claude auth status --json` exits 1 when signed out but still prints JSON.
- Terminals opened by the app set `CLAUDUO_PINNED=1` so `active.sh` doesn't switch them.
- If `accounts.json` can't be read, the app refuses to write it (never overwrite user data).
- `--show-panel` launch argument opens the panel at start (for checking the UI).
- Not notarized: ad-hoc signed; installer clears the quarantine flag.
