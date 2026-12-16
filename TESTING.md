# Testing and validation

## Verified CI baseline — 2026-12-16

Lua 5.1 syntax checks and the standalone mocked metrics test passed.

[View the recorded successful GitHub Actions run](https://github.com/KylesWilliams/imperial-devkit/actions/runs/49779841954). This result applies to that revision; consult Actions for the status of later changes.

## Runtime status

Not yet verified in the actual game or engine. The following checklist is pending, not a completed test report.

## Manual Garry's Mod acceptance checklist

1. Install on a staging dedicated server and connect a test client; check the server and client consoles for Lua errors.
2. Verify instrumentation is disabled by default on a fresh configuration. Enable it via the documented console variable.
3. Instrument a deterministic function using Measure and Wrap. Verify exact return values, nil handling, error propagation and nonzero timings.
4. Run the report, hook and reset commands on the dedicated server console; confirm they cannot be invoked successfully from a regular player's client.
5. Open the client panel, refresh metrics and confirm no server-only information is shown.
6. Compare baseline and instrumented performance using the same controlled workload. Document player count, tickrate, hardware, duration and measurement overhead.

Mocked tests do not validate GLua engine APIs or real server performance.
