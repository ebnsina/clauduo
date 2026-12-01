# Clauduo

macOS menu bar / notch app (Swift 6 toolchain, Swift 5 language mode, SwiftUI + AppKit, SwiftPM only, no Xcode project) that manages several Claude Code accounts via separate `CLAUDE_CONFIG_DIR` folders.

## Commands
- `swift test`: core tests. `swift build`: app. `scripts/build-app.sh <version>`: universal `.app` + zip in `dist/`.
- Release: push tag `vX.Y.Z`; `.github/workflows/release.yml` builds and attaches `Clauduo.zip`. `install.sh` downloads `releases/latest/download/Clauduo.zip`, so keep that asset name.

- Site: `cd site && npm run check`, `SITE_URL=https://… npm run build` (fails without it; add `BASE_PATH=/clauduo` for GitHub Pages, which `.github/workflows/pages.yml` does on push to main). Links to pages use `resolve()` from `$app/paths`, never a bare `/`. Noor UI components live in `site/src/lib/ui/`: never edit them; fix in `~/Sites/noor-ui`, then `node ~/Sites/noor-ui/bin/cli.js add <name> --overwrite`. Imports use `#lib/…` (SvelteKit 3). Bonny (Fontshare, ITF FFL) is downloaded by `site/scripts/fetch-fonts.sh` (runs before dev and build) into gitignored `site/src/fonts/`: its licence forbids committing it to a public repo.

## Layout
- `Sources/ClauduoCore`: pure logic (AccountList rules, AccountStore JSON, Shell text, AuthStatus). All account rules go here, with tests.
- `Sources/Clauduo`: App.swift (delegate, status item/notch switch), NotchPanel, PanelView, AppModel (actions, persistence), ClaudeCLI (runs `claude`).

## Gotchas
- Apps launched from Finder lack the shell PATH: `claude` is found via `$SHELL -lic 'command -v claude'`.
- `claude auth status --json` exits 1 when signed out but still prints JSON.
- Terminals opened by the app set `CLAUDUO_PINNED=1` so `active.sh` doesn't switch them.
- If `accounts.json` can't be read, the app refuses to write it (never overwrite user data).
- Usage: `StatusLineTap` wraps each account's `statusLine.command` as `CLAUDUO_NEXT='<theirs>' /bin/sh '<tap>'` and unwraps it on turn-off; the tap writes `<folder>/.clauduo-usage.json`. `rate_limits` only appears after the first reply, Pro/Max/Team only.
- `--show-panel` launch argument opens the panel at start. `Clauduo --snapshot out.png [--settings]` renders the panel (or Settings page) to a PNG after 3 s and quits: use it to look at UI changes. A debug build has its own defaults; pass `-tracksUsage YES` to see usage.
- Not notarized: ad-hoc signed; installer clears the quarantine flag.
