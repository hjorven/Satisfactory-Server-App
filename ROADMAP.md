# Roadmap

Features for the app and the server's web service. Numbers are the original
feature IDs from the commit history.

## Control

- [x] **#1 Save games and backups.** Load and delete saves, restore a backup
  with one tap. The server keeps backups locally and on a NAS; the app shows
  both counts. (`/api/saves*`, `/api/backups`)
- [x] **#2 Change server settings live.** Auto pause, save on disconnect,
  autosave interval. (`/api/settings`)
- [x] **#3 Restart schedule.** Daily restart at a set time, optionally only
  when nobody is online, with an ntfy warning beforehand, plus a one-off
  timer. (`/api/schedule`, `/api/restart-timer`) Warning players in the
  in-game chat is not possible.
- [x] **#4 Mod list.** Installed mods (folder or file, size). (`/api/mods`)
  Checking for updates against ficsit.app comes later.

## Monitoring

- [x] **#5 Map.** Native SwiftUI map with zoom and pan: players, markers,
  vehicles, building locations. (FRM `getPlayer`, `getMapMarkers`,
  `getFactory`, `getVehicles`)
- [x] **#6 Production stats.** Items per minute produced and consumed, usage
  in percent. (FRM `getProdStats`)
- [x] **#7 Host monitor.** Uptime, RAM, load, free and used disk space.
  (`/api/host`)
- [x] **#8 Transport.** Trains, vehicles and drones with derailment and
  autopilot status. (FRM `getTrains`, `getVehicles`, `getDrone`)
- [x] **Power history chart.** Production and consumption over time.

## Alerts

- [x] **#9 Alert center.** Turn events on or off (power failure, derailment,
  player joins or leaves, server down, low disk space), set the disk
  threshold, read the history. (`/api/alerts/*`)
- [x] **#10 Players online.** Who is online (name, health, dead), online and
  total count. (FRM `getPlayer`)

## Later

- [x] Home screen and lock screen widgets
- [ ] Live Activity and Apple Watch complication (power and players on the
  lock screen)
- [ ] Relay in-game chat or broadcast a message from the app
- [ ] Tech and milestone progress (game phase, space elevator parts)
- [ ] More than one server
- [ ] Automatic 7-day re-signing through SideStore once its Apple login
  (Anisette) works again
- [ ] Check installed mods for updates against ficsit.app
