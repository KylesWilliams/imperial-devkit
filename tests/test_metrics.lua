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

D.SetEnabled(false)
D.ResetNetwork()
assert(not D.RecordNetwork("send","example",8))
D.SetEnabled(true)
assert(D.RecordNetwork("send","example",8))
assert(D.RecordNetwork("send","example",16))
assert(D.RecordNetwork("receive","example",4))
assert(not D.RecordNetwork("bad","example",8))
assert(not D.RecordNetwork("send","example",0/0))
local network=D.NetworkSnapshot()
assert(#network==2 and network[1].messages==2 and network[1].bits==24 and network[1].peak==16)
network[1].bits=0
assert(D.NetworkSnapshot()[1].bits==24)
D.ResetNetwork()
for i=1,300 do D.RecordNetwork("send",tostring(i),1) end
assert(#D.NetworkSnapshot()==256)
D.ResetNetwork()
local entities=D.EntityCounts({"prop_physics","npc_citizen","prop_physics","",false},function(x) return x end)
assert(#entities==2 and entities[1].class=="prop_physics" and entities[1].count==2)
print("Network metadata and entity aggregation tests passed")

local w=D.NewSampleWindow(4)
assert(w:summary().count==0)
for i=1,5 do assert(w:push(i)) end
local s=w:summary()
assert(s.count==4 and s.min==2 and s.max==5 and s.mean==3.5 and s.p50==3 and s.p95==5)
assert(not w:push(-1) and not w:push(0/0) and not w:push(math.huge))
assert(w:summary().count==4)
w:reset()
assert(w:summary().count==0)
assert(not pcall(function() D.NewSampleWindow(2049) end))
print("Bounded frame-time window tests passed")
