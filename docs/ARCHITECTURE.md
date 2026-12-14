# How the app works

The app never talks to the game directly. It only talks to a web service
that runs next to the dedicated server (default port `3000`). That service
lives in a separate, private repository. It controls the server in Docker,
runs backups, watches for alerts, holds the token for the game's admin API and
passes on data from the
[Ficsit Remote Monitoring](https://github.com/porisius/FicsitRemoteMonitoring)
mod under `/api/frm/*`.

```text
iPhone app ──HTTP──> web service :3000 ──> Satisfactory server (Docker)
                                      └──> Ficsit Remote Monitoring mod
```

The full list of calls is in [API.md](API.md).

## Finding the server

Code: `ServerStore.startup()` and `autoDiscover()` in
[`Sources/ServerStore.swift`](../Sources/ServerStore.swift),
[`Sources/Discovery.swift`](../Sources/Discovery.swift).

1. On launch the app tries the last address that worked.
2. If that fails and a remote (Tailscale) address is set in Settings, it tries
   that one.
3. With no saved address, it shows the connect screen and browses the local network for the Bonjour
   service `_satisctl._tcp` for up to 5 seconds and uses the first answer.
   If nothing answers, it falls back to the remote address.

An address typed without a scheme gets `http://`, and an `http` address
without a port gets `:3000`.

## Logging in

| Level | How | Can do |
|---|---|---|
| Guest | automatic, no password | status, power, players, map, production, transport, host, alert history |
| Admin | password of the web service | start, stop, restart, backups, mods, restart schedule, alert settings |
| Game admin | Satisfactory admin password, on top of admin | save the game, list, load and delete saves, server settings, run or pause the factory simulation |

Both passwords are stored in the iOS Keychain and used again on the next
launch. The session is a cookie. When a status poll comes back with
`401` and the web service's "please log in first" error (or no error text),
the app connects and logs in again by itself. Other requests show the error
instead.

Logging out as admin calls `/api/logout` and then logs in again as a guest,
so the server ends the admin session as well.

## Polling

While connected, the app asks for the overview, the power circuits, the
players and the session info, then waits 5 seconds and starts again. The
last 180 samples feed the power chart. They are kept in memory only, so the
chart starts empty every time the app opens. Pull to refresh runs the same requests once. Other screens (map,
production, backups and so on) load their data when they open.

## Alerts

Push alerts do not come from the app. The web service watches the server and
sends them through [ntfy](https://ntfy.sh), so they arrive while the app is
closed and no paid Apple developer account is needed. In the app you pick the
events (power failure, derailed train, player joins or leaves, server down,
low disk space with a threshold in GB) and read the alert history.

To get the pushes, install the ntfy app and subscribe to the topic that is
set as `NTFY_TOPIC` on the server.

## Widget

Code: [`Widgets/SatisfactoryWidgetBundle.swift`](../Widgets/SatisfactoryWidgetBundle.swift).

The widget extension runs on its own and does not share settings with the
app. It logs in as a guest, reads `/api/overview` and `/api/players`, and asks
iOS to run it again after 20 minutes.

It gets its server addresses from the app. On launch and every time the app
saves its connection settings, it writes the last address in the home network,
the Tailscale address and the current address into the shared App Group
defaults and reloads the widget
([`Shared/SharedConfig.swift`](../Shared/SharedConfig.swift)). The widget
tries them in that order. So the widget only works after the app has
connected once, and no address is stored in the code or the IPA.

SideStore and AltStore rename App Groups when they sign the app (they add the
team ID). `SharedConfig.appGroup` reads the real name from the bundle's
`embedded.mobileprovision`, then from `ALTAppGroups` in Info.plist (written by
AltStore and older SideStore versions), and falls back to
`group.com.hjorven.satisfactoryserverapp` for Xcode builds.
