-- Standalone Lua 5.1 test harness for shared instrumentation only.
SysTime = os.clock
hook = {GetTable = function() return {Think = {a = true, b = true}} end}
unpack = unpack or table.unpack
dofile("lua/imperial_devkit/sh_metrics.lua")
local D = ImperialDevKit
local function returns(a) return a, nil, 3, nil end
local function pack(...) return {n=select("#", ...), ...} end
local r = pack(D.Measure("disabled", returns, 7))
assert(r.n == 4 and r[1] == 7 and r[3] == 3 and #D.Snapshot() == 0)
D.SetEnabled(true)
r = pack(D.Wrap("enabled", returns)(8))
assert(r.n == 4 and r[1] == 8 and r[3] == 3)
local ok, err = pcall(function() D.Measure("broken", function() error("example") end) end)
assert(not ok and tostring(err):find("example"))
assert(D.Metrics.broken.errors == 1 and D.Metrics.enabled.calls == 1)
assert(D.CountHooks()[1].count == 2)
D.Reset()
for i=1,300 do D.Record(tostring(i), 0.1) end
assert(#D.Snapshot() == 256)
D.Reset()
assert(#D.Snapshot() == 0)
print("Imperial DevKit metrics tests passed")

-- Invalid timings and labels must not create rows.
D.Record("", 1)
D.Record("negative", -1)
D.Record("nan", 0/0)
D.Record("infinite", math.huge)
D.Record(string.rep("x", 97), 1)
assert(#D.Snapshot() == 0)
D.Record("b", 0.02)
D.Record("a", 0.02)
D.Record("heavy", 0.03)
D.Record("heavy", 0.01, true)
local rows = D.Snapshot()
assert(rows[1].label == "heavy" and rows[1].calls == 2 and rows[1].errors == 1)
assert(math.abs(rows[1].total - 40) < 0.0001)
assert(math.abs(rows[1].average - 20) < 0.0001)
assert(rows[2].label == "a" and rows[3].label == "b")
D.SetEnabled(false)
D.Record("disabled", 1)
assert(#D.Snapshot() == 3)
D.Reset()
print("Imperial DevKit edge-case tests passed")
