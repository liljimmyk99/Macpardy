<div align="center">

<img src="Macpardy-icon.svg" alt="" width="128" height="128">

# Macpardy

### Turn your living room into a game show.

Host a Jeopardy-style trivia night from your Mac.<br>
Put the board on the TV, and let teams buzz in from their phones.

[![Latest release](https://img.shields.io/github/v/release/liljimmyk99/Macpardy?sort=semver&color=dfbd35)](https://github.com/liljimmyk99/Macpardy/releases/latest)
[![CI](https://github.com/liljimmyk99/Macpardy/actions/workflows/ci.yml/badge.svg)](https://github.com/liljimmyk99/Macpardy/actions/workflows/ci.yml)
![macOS 26.3+](https://img.shields.io/badge/macOS-26.3%2B-0d2c78)
[![PolyForm Noncommercial license](https://img.shields.io/badge/license-PolyForm%20Noncommercial-0d2c78)](LICENSE)

**[Download for Mac](https://github.com/liljimmyk99/Macpardy/releases/latest)** · [Feature tour](docs/features.md) · [Documentation](docs/README.md)

<img src="docs/images/hero-display.png" alt="The Display window mid-game: a Double Macpardy board with six categories, clues up to $2,000, and four team scores along the bottom" width="860">

</div>

Macpardy is a free Mac app that runs the whole show: the board, the clues, the
timer, the scores, the Daily Doubles and the final wager. Three complete games are built in, so
you can play tonight. There are no accounts, and players have nothing to install.

## One game, three screens

| 💻 Your Mac | 📺 The TV | 📱 Their phones |
|---|---|---|
| The **Control** window is yours alone: pick clues, see the correct response, run the timer and keep score. | The **Display** window is for the room: the board, clues, answers and scores, with animations. | A web page the app serves over your Wi-Fi. Teams scan a QR code and get a buzzer. |

## Phones become buzzers

<img src="docs/images/phone-buzzer.png" alt="The buzzer page on a phone, with a large green Buzz button for the team Quiz Khalifa" width="190" align="right">

Put the join screen on the TV. Each team scans the code, picks its name and is ready to buzz.

- **First buzz wins.** Near-simultaneous buzzes go to the team that's behind.
- **The clock is on.** The winning team gets 5 seconds to answer, counted down on every screen.
- **Wrong answer?** That team is locked out and everyone else can jump in.
- **Late arrivals welcome.** Bring the join screen back at any point in the game.
- **No phones? No problem.** Turn buzzers off and have teams answer out loud.

Friends on another network can join too, through an optional
[self-hosted server](docs/self-hosting.md).

<br clear="right">

<div align="center">
<img src="docs/images/join-qr.png" alt="The join screen on the Display, with a QR code, a link, the Game PIN and all four teams connected" width="760">
</div>

## You run the show

The clue, the correct response and the timer are all in one place, and only you can see the answer
until you reveal it. Award or deduct points with one click, and undo a scoring slip with ⌘Z.
Nearly everything has a [keyboard shortcut](docs/features.md#7-keyboard-shortcuts).

<div align="center">
<img src="docs/images/control.png" alt="The Control window during a clue, showing which team buzzed first, the correct response for the host only, a countdown ring, and score buttons for each team" width="760">
</div>

If the Mac restarts mid-game, pick up where you left off: every move is saved automatically.

## Write your own games

Fill in the board in the built-in editor, add pictures to clues and choose where the Daily Doubles
hide. Prefer a spreadsheet? Fill in the [CSV template](docs/csv-import.md) and import it.
Save a game as a single `.macpardy` file to share with another host.

<div align="center">
<img src="docs/images/editor.png" alt="The board editor, with a Daily Double clue open to edit its question, answer and picture" width="760">
</div>

## Finish with a Final

Teams send their wagers and type their answers on their phones. You reveal them on the TV one at a
time, for as much drama as you like.

<div align="center">
<img src="docs/images/final-macpardy.png" alt="Final Macpardy on the Display, showing the correct response above one team's matching answer and its $4,200 wager" width="760">
</div>

## And the finishing touches

- **Up to six teams**, each with its own name and color
- **Music and sound effects**, with a choice of soundtracks or your own audio file
- **Adjustable timers** for clues, answers and the Final
- **Animations** for the board, clues, Daily Doubles and scores, which respect Reduce Motion
- **Private by default**: the game runs on your Mac, and the built-in buzzers stay on your network

## Get started

1. **Download** `Macpardy.dmg` from the
   [latest release](https://github.com/liljimmyk99/Macpardy/releases/latest) and drag the app to
   Applications. You need macOS 26.3 or later.
2. **Open it.** Macpardy isn't notarized by Apple, so macOS blocks it the first time. Go to
   **System Settings > Privacy & Security** and click **Open Anyway**
   ([why?](EXPORTING.md#sharing-limits)).
3. **Play.** Pick a built-in game, press **Show Display** (⌘D) and drag that window to the TV.

A short tour greets you on first launch. If a phone won't connect, see
[troubleshooting](docs/troubleshooting.md).

## Build it yourself

Macpardy is written in Swift and SwiftUI. With Xcode 26 and [Tuist](https://tuist.io) installed:

```sh
tuist generate   # creates and opens Macpardy.xcodeproj
```

Then run the **Macpardy** scheme. [Getting started](docs/getting-started.md) covers tests and
builds, and the [documentation index](docs/README.md) covers the rest. Issues and pull requests
are welcome; start with [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[PolyForm Noncommercial 1.0.0](LICENSE) © 2026 Jimmy Kane

You can use, change and share Macpardy for any noncommercial purpose, such as game nights at home,
in schools and at charities. Commercial use needs separate permission. Releases up to 0.8.0 were
published under the MIT license and stay under it.
