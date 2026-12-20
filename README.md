# sauerbraten-server

Cube 2: Sauerbraten dedicated server built from the official 2020-12-29 source, to `ghcr.io/danpowell88/sauerbraten-server:latest`.

- Ports 28785/udp (game) + 28786/udp (server browser info). Registers with the master server (`updatemaster 1`).
- `/data/server-init.cfg` seeded once. Bots are added by players (`/addbot`, up to `serverbotlimit`).
- Patched to log `GW_JOIN name` / `GW_LEAVE name` for monitoring.
