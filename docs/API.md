# Web service API used by the app

The app talks to one HTTP service on the server (default port `3000`). This
file lists every call the app makes, taken from `Sources/APIClient.swift` and
`Widgets/SatisfactoryWidgetBundle.swift`. The service itself is not part of
this repository.

Sessions use a cookie. Log in first (as guest or admin), then call the other
endpoints with the same cookie. Every request that is not a GET sends a JSON
body, `{}` if there is nothing else to send.

## Errors

- `401` with `{"error": "Bitte zuerst anmelden."}` ("please log in first")
  or with no `error` field means the session expired. During a status poll
  the app logs in again; other calls show "not logged in".
- `401` with any other `error` text (for example a missing game admin login)
  is shown to the user as is.
- Any other non-2xx status with an `error` field is shown as that text,
  otherwise as `HTTP <code>`.

## Session

| Method | Path | Body | Notes |
|---|---|---|---|
| GET | `/api/health` | | Checked first when the app connects to an address. |
| POST | `/api/login/guest` | `{}` | Read-only session. |
| POST | `/api/login` | `{"password"}` | Admin session. Returns `{"role"}`. |
| POST | `/api/logout` | `{}` | Ends the session and clears the cookie. |
| GET | `/api/game-auth` | | `{"authenticated": bool}` for the game admin. |
| POST | `/api/game-auth` | `{"password"}` | Satisfactory admin password. Needed for saving, save games, server settings and simulation. |
| POST | `/api/game-auth/logout` | `{}` | |

## Status (polled every 5 s)

| Method | Path | Returns |
|---|---|---|
| GET | `/api/overview` | running, status, cpu, ramMB, paused, power totals, alerts, role |
| GET | `/api/frm/getPower` | power circuits with production, consumption, capacity, battery, fuse |
| GET | `/api/players` | FRM `getPlayer` plus `lastSeen`, `onlineMs`, `distanceM` tracked by the service |
| GET | `/api/frm/getSessionInfo` | session name, in-game day and time, total play time |

## Other data

| Method | Path | Returns |
|---|---|---|
| GET | `/api/worldstats` | building count, total play duration |
| GET | `/api/frm/getProdStats` | items with current and max production and consumption |
| GET | `/api/frm/getTrains` | trains with status, speed, mass, derailed flag |
| GET | `/api/frm/getVehicles` | vehicles with speed, autopilot, location |
| GET | `/api/frm/getDrone` | drones with stations, flying mode, speed |
| GET | `/api/frm/getMapMarkers` | map markers |
| GET | `/api/frm/getFactory` | buildings (only the location is used) |
| GET | `/api/host` | uptime, memory, load, CPU count, disk |
| GET | `/api/mods` | installed mods and whether the mod folder exists |

## Actions (admin)

The app only offers these to an admin. Rows marked "game admin" also need
the game admin login.

| Method | Path | Body | Notes |
|---|---|---|---|
| POST | `/api/control/start` | `{}` | 120 s timeout |
| POST | `/api/control/stop` | `{}` | 120 s timeout |
| POST | `/api/control/restart` | `{}` | 120 s timeout |
| POST | `/api/control/save` | `{}` | 120 s timeout. Game admin. |
| POST | `/api/simulation` | `{"mode", "minutes"}` | `mode` is `"run"` or `"pause"`; `minutes: 0` runs with no end. Needs game admin. |
| GET | `/api/saves` | | Lists saves and sessions. Game admin. |
| POST | `/api/saves/<name>/load` | `{}` | 120 s timeout. Game admin. |
| DELETE | `/api/saves/<name>` | `{}` | Game admin. |
| GET | `/api/backups` | | Backups plus status (last run, local count, NAS reachable, NAS count). |
| POST | `/api/backups/run` | `{}` | |
| POST | `/api/backups/<name>/restore` | `{}` | 180 s timeout. Stops and restarts the server. |
| GET / POST | `/api/settings` | `{"autoPause", "autoSaveOnDisconnect", "autosaveInterval"}` | Game admin. |
| GET / POST | `/api/alerts/config` | `{"power", "derail", "playerJoin", "playerLeave", "serverDown", "lowDisk", "lowDiskGB"}` | |
| GET | `/api/alerts/history` | | `{"history": [{time, type, message}]}` |
| GET / POST | `/api/schedule` | `{"enabled", "time", "skipIfPlayers", "warnMinutes"}` | Daily restart. |
| GET | `/api/restart-timer` | | `{"active", "at"}` |
| POST | `/api/restart-timer` | `{"minutes"}` or `{"cancel": true}` | One-off restart. |

Requests without their own timeout give up after 12 seconds. The widget uses
6 seconds.
