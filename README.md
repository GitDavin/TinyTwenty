# Tiny Twenty

A SwiftUI iOS app with **20 minigames**, a **StandBy score widget**, and a game you can play from the **Dynamic Island**.

## Features

- **20 minigames.** Games 1 to 19 are 20-second score attacks, and game 20 (Dodge Island) has no timer.
- **StandBy / Home Screen widget.** Shows your total best score across all games and how many of the 20 you've played.
- **Dynamic Island game.** Dodge Island runs as a Live Activity. Use the ◀ ▶ buttons in the expanded island to move your ship. The game advances one step per tap.
- **Best scores** are saved for every game.

## The games

| # | Game | # | Game |
|---|------|---|------|
| 1 | Tap Rush | 11 | Bubble Burst |
| 2 | Target Pop | 12 | Green Light |
| 3 | Ink Clash | 13 | Emoji Hunt |
| 4 | Math Blitz | 14 | Shade Spotter |
| 5 | Odd One Out | 15 | Star Count |
| 6 | Bigger Number | 16 | Slider Aim |
| 7 | Whack-a-Mole | 17 | Double Dice |
| 8 | Opposite Day | 18 | Perfect Timing |
| 9 | Even or Odd | 19 | Rock Paper Win |
| 10 | Prime Time | 20 | Dodge Island |

## Tech

- **Language:** Swift 5.9
- **Frameworks:** SwiftUI, WidgetKit, ActivityKit, AppIntents
- **Requires:** iOS 17+. The Dynamic Island needs an iPhone 14 Pro or newer.
- **Project generation:** [XcodeGen](https://github.com/yonaskolb/XcodeGen) builds the Xcode project from `project.yml`.

## Files

| File | Purpose |
|------|---------|
| `TinyTwentyApp.swift` | App entry point, game list, 20-second game shell |
| `Games.swift` | All 20 minigames |
| `Game.swift` | Shared game state, score storage, Live Activity data |
| `Intents.swift` | Buttons used inside the Dynamic Island |
| `Widgets.swift` | StandBy score widget and Dynamic Island view |
| `project.yml` | XcodeGen project definition |

## Building an IPA (no Mac needed)

A GitHub Actions workflow in `.github/workflows/build.yml` builds an **unsigned** IPA on a free macOS runner.

1. Open the **Actions** tab.
2. Run **Build unsigned IPA**, or push a commit to `main`.
3. When it finishes, download **TinyTwenty-ipa** from the run's **Artifacts**.

## Installing on an iPhone

The IPA is unsigned, so it must be signed before it installs. Tools like Sideloadly or AltStore can sign it with your own Apple ID.

- Apps signed with a free Apple ID expire after 7 days and need reinstalling.
- The **widget and Dynamic Island may not work** with a free Apple ID, because they depend on App Groups. The paid Apple Developer Program ($99/year) supports them fully.
- Change `com.example` in `project.yml` to your own bundle ID prefix if you sign with a paid account.

## Notes
Remember To Sign The Ipa with Sideloadly Download from Sideloadly.io
- Live Activities can't animate in real time, so the Dynamic Island game is turn-based.
- This project was written without being compiled locally, so the first build may need small fixes.
