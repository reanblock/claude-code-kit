# Herdr

[Herdr](https://herdr.dev/) runs coding agents (Claude Code, etc.) inside a background server on your machine, so they keep running when you close the window. A sidebar shows which agents are working, done, or waiting on you. Remote machines can be added over SSH.

There are two separate products: the **App** and the **TUI**.

## Install the App

macOS / Linux:

```bash
curl -fsSL https://releases.herdr.dev/app/install.sh | sh
```

Or download the [DMG](https://releases.herdr.dev/app/Herdr.dmg) on macOS.

More options: [herdr.dev/download](https://herdr.dev/download/)

## Install the TUI

macOS / Linux:

```bash
curl -fsSL https://herdr.dev/install.sh | sh
```

Homebrew, Nix and manual installs: [herdr.dev/tui/docs/install](https://herdr.dev/tui/docs/install/). Source: [github.com/herdrdev/herdr](https://github.com/herdrdev/herdr).

## App vs TUI

| | App | TUI |
|---|---|---|
| Interface | Desktop GUI | Terminal UI (the original Herdr) |
| Server | `herdr-core` | Its own built-in server |
| Remote machines | `hc machine add <name>` | `herdr machine add <name>` |
| Mobile | Official Herdr mobile app ([iOS](https://apps.apple.com/app/id6828898364) / [Android](https://play.google.com/store/apps/details?id=dev.herdr.app)) | [Heeler](#heeler-iphone--ipad) on iPhone / iPad |

**The two servers are not shared.** Agents started in the TUI do not appear in the App, and vice versa — pick one per workflow.

**iPhone + TUI:** the official Herdr mobile app only connects to the App's `herdr-core` server. To use the TUI from an iPhone, use [Heeler](#heeler-iphone--ipad) instead.

## Heeler (iPhone / iPad)

[Heeler](https://heelerapp.com/) is a free, open-source (Apache-2.0) iPhone and iPad app for managing coding agents on your own machines over SSH. It is made by a third party, not by the Herdr team. It works with the Herdr TUI, the Herdr App (`herdr-core`), Tmux and Rex.

- Lists every agent on every machine, with agents waiting on you shown first.
- Lets you answer an agent from a chat view, or open its real terminal.
- Sends push notifications and Lock Screen Live Activities when an agent is waiting on you or done.
- Shows Claude Code and Codex usage limits.

Requirements: iOS 18 or newer, SSH turned on for the machine, and, for the TUI, Herdr 0.7.5 or newer.

**Pair with the TUI** (macOS / Linux): install [Heeler from the App Store](https://apps.apple.com/us/app/id6797263135), then run these on the machine and scan the QR code:

```bash
herdr plugin install ZingerLittleBee/Heeler --ref plugin --yes
herdr plugin action invoke heeler.pair
```

For other setups, enter the machine's address in the app. Docs: [docs.heelerapp.com](https://docs.heelerapp.com/) · Source: [github.com/ZingerLittleBee/Heeler](https://github.com/ZingerLittleBee/Heeler)

## Docs

- [Guide](https://herdr.dev/guide/)
- [herdr-core](https://herdr.dev/core/)
- [TUI docs](https://herdr.dev/tui/)
- [Mobile](https://herdr.dev/mobile/)
