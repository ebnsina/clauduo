# Clauduo

Switch between your Claude Code accounts (office, personal, client work) from the macOS menu bar or the notch. Each account keeps its own login, so you never sign out of one to use another.

Website: **https://ebnsina.github.io/clauduo/**

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/ebnsina/clauduo/main/install.sh | bash
```

This downloads the latest release into `/Applications`, opens it, and puts an icon in your menu bar. Run the same line again to update.

Prefer to do it by hand? Download `Clauduo.zip` from the [latest release](https://github.com/ebnsina/clauduo/releases/latest), unzip it, move `Clauduo.app` to Applications, then right-click it and choose **Open** the first time (the app isn't notarized by Apple, so macOS asks once).

**Needs:** macOS 14 (Sonoma) or later, and [Claude Code](https://claude.com/code) installed.

## Features

- **Lives in the menu bar or the notch.** Pick in Settings. On a MacBook with a notch, a slim black tab wraps the notch; hover or click it to open the panel.
- **Add, rename and remove accounts.** Each new account gets its own folder (`~/.claude-office`, `~/.claude-personal`, …), so its login is kept apart. Your existing login in `~/.claude` becomes the first account.
- **See who's signed in.** Each account shows its email and plan, or "Not signed in".
- **Open Claude Code as any account** in a new Terminal window, with one click.
- **Sign in and out** per account.
- **Choose the active account for your terminal.** Click an account to make it active; with the shell hook on, every new terminal runs `claude` as that account.
- **See plan usage.** Click **Turn on** in the panel (or Settings → **Show plan usage**) to see each account's 5-hour and weekly limits with reset times, plus the model, context and cost of its last session. The active account's 5-hour figure shows in the menu bar or notch.
- **Copy a terminal command** for any account, to paste into whichever terminal you use.
- **Open at login.**

## How it works

Claude Code reads its settings and login from the folder in `CLAUDE_CONFIG_DIR` (default `~/.claude`). Clauduo gives each account its own folder and runs `claude` with that variable set:

| Action | What runs |
| --- | --- |
| Open | `CLAUDE_CONFIG_DIR=~/.claude-office claude` in a new Terminal window |
| Sign in | `claude auth login` for that folder |
| Status | `claude auth status --json` for that folder |
| Active account | writes `~/.config/clauduo/active.sh`, which new shells source |
| Plan usage | puts a small script in front of each account's status line that saves Claude Code's [status line data](https://code.claude.com/docs/en/statusline) to `<folder>/.clauduo-usage.json`, then runs your own status line |

The shell hook is one line Clauduo can add to `~/.zshrc` for you (Settings → **Add to ~/.zshrc**):

```sh
[ -f "$HOME/.config/clauduo/active.sh" ] && . "$HOME/.config/clauduo/active.sh"
```

Windows Clauduo opens stay on their own account even if you change the active one later.

Usage shows for Pro, Max and Team plans, after an account's first Claude Code reply, and updates as you use it. Turning **Show plan usage** off puts each account's status line back as it was. Clauduo rewrites each `settings.json` with sorted keys when it adds or removes the script; nothing else in it changes.

Removing an account only forgets it unless you tick **Also sign out and move its folder to the Trash**. The `~/.claude` folder is never deleted.

Your account list is stored in `~/Library/Application Support/Clauduo/accounts.json`. Nothing leaves your Mac.

## Development

```sh
swift test                      # unit tests for the account rules and shell text
swift run Clauduo               # run from source
scripts/build-app.sh 0.1.0      # build dist/Clauduo.app and dist/Clauduo.zip
```

- `Sources/ClauduoCore`: account list rules, storage and shell text, with no UI. Tested.
- `Sources/Clauduo`: the app (menu bar item, notch tab, SwiftUI panel, running `claude`).
- `site/`: the landing page (SvelteKit + [Noor UI](https://github.com/ebnsina/noor-ui), prerendered). `cd site && npm install && npm run dev`; build with `SITE_URL=https://… npm run build` into `site/build/`. The Bonny typeface is downloaded from [Fontshare](https://www.fontshare.com/fonts/bonny) on first dev or build run and never committed (its licence allows self-hosting, not redistribution).

Releases are built by GitHub Actions when a `v*` tag is pushed. The website deploys to GitHub Pages on every push to `main` that touches `site/`.

## License

MIT. See [LICENSE](LICENSE). Made by [Ebn Sina](https://github.com/ebnsina).
