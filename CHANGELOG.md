# Changelog

## 0.2.3 (2026-12-01)

- Website: the hero fills exactly one screen; the panel picture has its own row below it; no more doubled rule above the features grid.
- The menu bar shows the active account's usage ("5h 23% · W 40%") instead of its name, and turns red with the reset time when a limit is 80% used. The notch shows the higher of the two. Hover for the account name and every figure.
- Fixed: when Claude Code reported only a weekly limit, the menu bar showed the account name instead of usage.
- Website: Instrument Serif headings and Geist text, replacing Bonny; the panel picture matches the app.

## 0.2.2 (2026-12-01)

- Simpler panel: each account shows its name, email and plan, and one line of usage. Reset times and the last session's details are in the tooltip.
- Settings, sign-in refresh, About and Quit now live on their own Settings page, behind the gear.
- Website: Bonny typeface and a dithered hero background.

## 0.2.1 (2026-12-01)

- The panel now offers to turn on plan usage, instead of leaving it hidden in Settings.
- About line in Settings: version, credit to Ebn Sina, website and source links.
- Website published at https://ebnsina.github.io/clauduo/, with an About section.

## 0.2.0 (2026-12-01)

- Plan usage: 5-hour and weekly limits with reset times for each account, plus the last session's model, context and cost. The active account's 5-hour figure shows in the menu bar or notch. Off by default; turn on in Settings.
- Landing page in `site/`.

## 0.1.0 (2026-12-01)

- First release: menu bar or notch panel to add, rename, remove, sign in to and open separate Claude Code accounts.
- Active account for new terminals through an optional `~/.zshrc` hook.
- One-line installer.
