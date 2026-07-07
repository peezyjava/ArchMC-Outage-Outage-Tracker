# ArchMC Status Monitor

An independent uptime and player-count monitor for the ArchMC network
(`arch.mc`), written in pure Java 21 with no framework dependencies.

## Get it running (30 seconds)

1. Click the green **Code** button above → **Download ZIP**
2. Extract the ZIP anywhere
3. Double-click **`start.bat`**

The dashboard opens at http://localhost:8080 and starts collecting data.
You need Java on your PC — if you play Minecraft Java Edition you already
have it (`start.bat` finds the launcher's bundled Java automatically).

It pings the server every 30 seconds using a from-scratch implementation of
the Minecraft **Server List Ping** protocol (the same wire protocol the
vanilla client uses for the multiplayer server list, including SRV record
resolution), records every sample in SQLite, detects outages, and serves a
live dashboard.

## What the dashboard shows

- Current status, player count, and ping latency
- Uptime percentages over 24 hours / 7 days / 30 days
- Player-count and latency history graphs (6h to 30d ranges)
- A full outage log: when the server went down, when it recovered, for how long
- Total downtime over the last 7 days

## Running it

Double-click **`start.bat`** (or the "ArchMC Monitor" desktop shortcut).
It starts the monitor minimized in the background and opens the dashboard at
http://localhost:8080 — if the monitor is already running, it just opens the
dashboard. Close the minimized "archmc status monitor" window to stop it.

For development there are also PowerShell scripts:

```powershell
.\build.ps1        # compile (once, and after code changes)
.\run.ps1 -Once    # single test ping, prints the result and exits
.\run.ps1          # start monitoring + dashboard in the foreground
```

Uses `JAVA_HOME` if set; otherwise falls back to the JDK 21 bundled with the
Minecraft launcher. Any JDK 17+ works.

## Configuration (`config.json`)

| Key                   | Default   | Meaning                                    |
|-----------------------|-----------|--------------------------------------------|
| serverAddress         | arch.mc   | Server to monitor                          |
| serverPort            | 25565     | Port (SRV records are honored)             |
| pollIntervalSeconds   | 30        | Time between pings                         |
| failureThresholdPings | 2         | Consecutive failures before it counts as an outage |
| timeoutSeconds        | 10        | Ping timeout                               |
| webPort               | 8080      | Dashboard port                             |

## Design notes

- A single failed ping never counts as an outage (could be a local network
  blip); an outage opens after two consecutive failures and is backdated to
  the first one.
- Uptime is computed from recorded samples only, so time the monitor itself
  was off never counts against the server.
- Storage is one SQLite file (`status.db`), roughly 5 MB per month at the
  default interval.

## Libraries

Only three small ones, in `libs/`: Gson (JSON), sqlite-jdbc (storage),
slf4j-nop (silences the sqlite driver's logging). The web server is the
JDK's built-in `com.sun.net.httpserver`.
