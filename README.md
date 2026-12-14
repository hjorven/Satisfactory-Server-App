<p align="center">
  <img src="docs/banner.svg" alt="Satisfactory Server: Check and control a Satisfactory dedicated server from an iPhone." width="100%">
</p>

<p align="center">
  <a href="#install"><b>Install</b></a> ·
  <a href="https://jorven.de">jorven.de</a> ·
  <a href="#run-locally">Run locally</a>
</p>

Check and control a Satisfactory dedicated server from an iPhone.

## Features

- Five tabs: Overview, Power, Players, Control and Settings. The interface
  text is in German.
- Power chart of production and consumption over the last 15 minutes
  (180 samples, one every 5 seconds), plus every circuit with capacity,
  battery level and blown fuses.
- Start, restart, stop and save the server. Keep the factory running while
  nobody is online, permanently or for 30 or 60 minutes.
- Load and delete save games, start a backup and restore one from local disk
  or the NAS.
- Map of the world (a 2048 x 2048 image) with players, map markers, vehicles
  and building footprints. Pinch zoom stays anchored between your fingers.
- Players with health, last seen, tracked play time and distance walked.
  Trains, vehicles and drones with derailment and autopilot status.
- Widgets for the home screen (small, medium, large) and the lock screen
  (circular, rectangular, inline) with server status, players online and the
  power balance. They refresh every 20 minutes.

## The hard part

There is no Mac. The Xcode project is not in the repo at all: XcodeGen
creates it from [`project.yml`](project.yml), and every build runs on a
GitHub Actions `macos-26` runner
([`.github/workflows/build.yml`](.github/workflows/build.yml)) with code
signing switched off. Signing happens on the phone instead. SideStore or
AltStore signs the unsigned IPA with a free Apple ID when it installs it from
[`apps.json`](apps.json), and the workflow updates that file on every version
tag. The catch is that a free Apple ID only signs for 7 days, so the app has
to be refreshed every week.

## Tech stack

- Swift 5 and SwiftUI on iOS 26, with the Liquid Glass styles
- Swift Charts for the power history, WidgetKit for the widgets
- Network framework to find the server with Bonjour (`_satisctl._tcp`)
- iOS Keychain for the two passwords
- Backend: a web service next to the game server (port 3000), kept in a
  separate private repository. It runs the server in Docker, makes backups,
  sends alerts through ntfy and passes on data from the Ficsit Remote
  Monitoring mod. Every endpoint the app uses is listed in
  [docs/API.md](docs/API.md).
- Build and release: XcodeGen, GitHub Actions, GitHub Releases

How the app finds the server, logs in and gets alerts is described in
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Install

1. Set up SideStore or AltStore on the iPhone with a free Apple ID.
2. Add this source:

   ```text
   https://raw.githubusercontent.com/hjorven/Satisfactory-Server-App/main/apps.json
   ```

3. Install "Satisfactory". It needs iOS 26.

The source points to the IPA of the latest
[GitHub release](https://github.com/hjorven/Satisfactory-Server-App/releases).
The app only works together with the server-side web service, which is not
public.

## Run locally

Requirements: a Mac with Xcode 26 and Homebrew.

```bash
git clone https://github.com/hjorven/Satisfactory-Server-App.git
cd Satisfactory-Server-App
brew install xcodegen
xcodegen generate
open SatisfactoryServerApp.xcodeproj
```

Then run the `SatisfactoryServerApp` scheme on an iPhone simulator or a
connected device.

Without a Mac, push to `main` and download `Satisfactory.ipa` from the
artifacts of the workflow run. To publish a release, push a version tag:

```bash
git tag v1.1.0
git push origin v1.1.0
```

The widget cannot read the app's settings, so its server addresses are set in
code (`Fetcher.bases` in
[`Widgets/SatisfactoryWidgetBundle.swift`](Widgets/SatisfactoryWidgetBundle.swift)).
Change them before you build for another server.

## Project structure

```text
Satisfactory-Server-App/
├── project.yml                  XcodeGen project: app and widget extension
├── Sources/
│   ├── App.swift                entry point
│   ├── APIClient.swift          every HTTP call to the web service
│   ├── ServerStore.swift        app state, connecting, polling, actions
│   ├── Discovery.swift          Bonjour search for the server
│   ├── Keychain.swift           password storage
│   ├── Models.swift             JSON models
│   └── Views/                   one SwiftUI view per screen
├── Widgets/                     WidgetKit extension
├── Resources/Assets.xcassets    app icon, accent colour, world map
├── .github/workflows/build.yml  build, release, apps.json update
├── apps.json                    SideStore/AltStore source (German text)
├── docs/                        API reference, architecture, banner
└── ROADMAP.md                   done and planned features
```

## Credits

Most live game data (power, players, trains, map, production) comes from the
[Ficsit Remote Monitoring](https://github.com/porisius/FicsitRemoteMonitoring)
mod by porisius, which runs on the server. The web service passes its
endpoints through under `/api/frm/`.

## License

No license yet. Ask before reusing the code.

---

<p align="center"><sub>Made in Berlin by <a href="https://jorven.de">Jorven</a></sub></p>
