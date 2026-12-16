# Imperial DevKit

[![CI](https://github.com/KylesWilliams/imperial-devkit/actions/workflows/lua.yml/badge.svg?branch=main)](https://github.com/KylesWilliams/imperial-devkit/actions/workflows/lua.yml)

**Development preview · v0.3.0 · MIT · Garry's Mod / GLua**

An independent developer diagnostics addon. Identify expensive code paths in custom addons without modifying global hooks, intercepting network messages, or requiring a proprietary gamemode.

## Installation

Copy the repository into `garrysmod/addons/imperial-devkit/` so `lua/autorun/imperial_devkit.lua` is inside it. Restart the game/server. No external dependencies.

## Commands

| Command | Context | Purpose |
|---|---|---|
| `imperial_devkit_enabled 1` | Server console | Enable server instrumentation (default 0) |
| `imperial_devkit_report` | Server console | Print map, player/entity count, memory and timed metrics |
| `imperial_devkit_hooks` | Server console | Count registered handlers per hook event |
| `imperial_devkit_reset` | Server console | Reset server counters |
| `imperial_devkit_client_enabled 1` | Client console | Enable local instrumentation (default 0) |
| `imperial_devkit` | Client console | Open local metrics panel |

## API

```lua
local D = ImperialDevKit
local function expensiveWork(n)
    local total = 0
    for i = 1, n do total = total + i end
    return total
end
local result = D.Measure("example.sum", expensiveWork, 5000)
local timed = D.Wrap("example.wrapped", expensiveWork)
print(timed(100))
```

Measure forwards arguments and return values, including nils. When enabled, it records elapsed time and failures; errors are rethrown. Wrap returns a reusable function. Record(label, seconds, failed) accepts manually collected timings; Snapshot() returns rows sorted by cumulative time. Reset() clears metrics in the current Lua realm. Use static, non-sensitive labels. Maximum 256 distinct labels per realm.

## Safety and scope

Disabled by default. Server reporting is restricted to the server console; the client panel shows local data only. No telemetry or outbound connections. Only explicitly instrumented functions are timed; this is not an engine-wide profiler or network packet analyzer. Profiling adds overhead and is intended for non-yielding callbacks.

## Tests and status

Run `lua5.1 tests/test_metrics.lua` for mocked instrumentation tests. In-game UI and dedicated-server performance are not verified; test on a staging server before production use.

Independent community project, not affiliated with Facepunch. No Imperial Medieval server code is included.

## Imperial Open Source

Companion standalone projects:
- [imperial-model-tools](https://github.com/KylesWilliams/imperial-model-tools)
- [imperial-ui](https://github.com/KylesWilliams/imperial-ui)

See [TESTING.md](TESTING.md) for verified CI results and outstanding engine acceptance tests. These libraries do not require or include the private Imperial game server.

## Explicit network and entity diagnostics

When instrumentation is enabled, call `ImperialDevKit.RecordNetwork("send", "my_addon.event", 128)` or `RecordNetwork("receive", name, bits)` from your own code. `bits` is the caller-supplied payload length, not wire bandwidth. `NetworkSnapshot()` returns per-direction/channel message counts, total and peak payload bits (maximum 256 rows). The server console commands `imperial_devkit_network` and `imperial_devkit_network_reset` report and clear these counters. `imperial_devkit_entities` lists the 50 most common entity classes; it does not expose entity internals. There is no automatic interception, packet content capture or per-player tracking. Game verification remains pending.

## Rolling client frame latency

Enable `imperial_devkit_client_enabled 1` and open `imperial_devkit`. While the diagnostics panel is visible, it samples up to 600 recent frame times, refreshes the table every two seconds and reports mean, P95 and P99 in milliseconds. Reset samples using the panel button. These observations include the cost of the open diagnostics panel, are not a whole-session benchmark and do not measure server tick latency. No samples are uploaded. The bounded window calculations have pure Lua tests; actual panel performance is unverified.
