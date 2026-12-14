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
3. With no saved address, it browses the local network for the Bonjour
   service `_satisctl._tcp` for up to 5 seconds and uses the first answer.
   If nothing answers, it falls back to the remote address.

An address typed without a scheme gets `http://`, and an `http` address
without a port gets `:3000`.

## Logging in

| Level | How | Can do |
|---|---|---|
| Guest | automatic, no password | see everything |
| Admin | password of the web service | start, stop, restart, backups, settings, restart schedule, alerts |
| Game admin | Satisfactory admin password, on top of admin | save the game, run or pause the factory simulation |

Both passwords are stored in the iOS Keychain and used again on the next
launch. The session is a cookie. When a request comes back with the web
service's "please log in first" error, the app logs in again by itself.

## Polling

While connected, the app asks for the overview, the power circuits, the
players and the session info every 5 seconds. The last 180 samples (about 15 minutes) feed the
power chart. Pull to refresh does the same request once. Other screens (map,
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
again after 20 minutes. Its server addresses are a fixed list in
`Fetcher.bases`, tried in order: home network first, then Tailscale.
