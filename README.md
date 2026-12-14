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
- Power chart of production and consumption: the last 180 samples, taken
  about every 5 seconds while the app is open (roughly 15 minutes). Every
  circuit with capacity, battery level and blown fuses.
- Start, restart, stop and save the server. Keep the factory running while
  nobody is online, permanently or for 30 or 60 minutes.
- Admin tools: load and delete save games, start and restore backups, change
  auto pause and the autosave interval, list installed mods, plan a daily or
  one-off restart, choose which events send an alert.
- Map of the world (a 2048 x 2048 image) with players, map markers, vehicles
  and up to about 2000 building locations as dots. Pinch zoom stays anchored
  between your fingers.
- Players with health, last seen, tracked play time and distance walked.
  Production per item, trains, vehicles and drones (derailment, autopilot),
  and the host machine's uptime, RAM, load and disk space.
- Widgets for the home screen (small, medium, large) and the lock screen
  (circular, rectangular, inline) with server status, players online and the
  power balance. They ask iOS for a refresh every 20 minutes.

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

Without a Mac, open a pull request or push to `main` and download the
`Satisfactory-ipa` artifact (a zip with `Satisfactory.ipa` inside) from the
workflow run. To publish a release, push a version tag:

```bash
git tag v1.1.0
git push origin v1.1.0
```

The app shares its server addresses with the widget through the App Group
`group.com.hjorven.satisfactoryserverapp`
([`Shared/SharedConfig.swift`](Shared/SharedConfig.swift)). When you build
in Xcode, your signing team needs that App Group; a free personal team may
not offer it. In CI the build is
unsigned; the workflow only adds an ad-hoc signature so the App Group
entitlements from [`Entitlements/`](Entitlements) are inside the IPA, and
SideStore or AltStore sign it properly on install.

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
├── Shared/                      code used by app and widget (App Group)
├── Entitlements/                App Group entitlements for both targets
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
