# Documentation

New here? The [main README](../README.md) shows what Macpardy does.

## Hosting a game

| Doc | What's in it |
|---|---|
| [features.md](features.md) | What the app does and how a game flows, including [keyboard shortcuts](features.md#7-keyboard-shortcuts) |
| [csv-import.md](csv-import.md) | Creating a game from a spreadsheet |
| [self-hosting.md](self-hosting.md) | Running the buzzer server in Docker so phones on other networks can join |
| [troubleshooting.md](troubleshooting.md) | Phones can't connect, logs, common build problems |

## Working on the app

| Doc | What's in it |
|---|---|
| [AGENTS.md](../AGENTS.md) | Conventions for contributors and coding agents (read this first) |
| [CONTRIBUTING.md](../CONTRIBUTING.md) | The short contributor workflow |
| [getting-started.md](getting-started.md) | Build, run, test, and play a first game |
| [how-to.md](how-to.md) | Recipes: add a setting, a view, a string, a sound, a shortcut; change a file format; release |
| [architecture.md](architecture.md) | State, windows, phases, persistence, buzzer subsystem |
| [file-structure.md](file-structure.md) | Where everything lives |
| [EXPORTING.md](../EXPORTING.md) | Building a `.app` / `.dmg` and cutting a release |

## Formats and protocols

| Doc | What's in it |
|---|---|
| [board-format.md](board-format.md) | Board file formats |
| [buzzer-protocol.md](buzzer-protocol.md) | Phone ⇄ app WebSocket protocol, and the host protocol |
| [sounds.md](sounds.md) | Sound effects and music |

## How it works

```
 Host's Mac                                             Players' phones
┌───────────────────────────────────────┐
│ Control window  ──►  GameState        │
│ Display window  ◄──  (one process)    │    Wi-Fi     ┌──────────────┐
│ Board editor                          │ ◄──────────► │ buzzer.html  │
│ Built-in buzzer server (port 8472) ───┼  WebSocket   │ (any browser)│
└───────────────────────────────────────┘              └──────────────┘
          optional: self-hosted buzzer server in Docker, for phones on other networks
```

Everything runs on the host's Mac in one process. The **built-in buzzer server** is the default
and serves phones on the same Wi-Fi. For players on other networks you can run the
[self-hosted buzzer server](self-hosting.md). More detail: [architecture.md](architecture.md).
