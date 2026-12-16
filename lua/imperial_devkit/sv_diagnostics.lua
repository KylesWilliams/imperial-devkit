local D = ImperialDevKit
local enabled = CreateConVar("imperial_devkit_enabled", "0", FCVAR_ARCHIVE,
    "Enable explicit Imperial DevKit server instrumentation", 0, 1)
D.SetEnabled(enabled:GetBool())
cvars.AddChangeCallback("imperial_devkit_enabled", function(_, _, value)
    D.SetEnabled(tonumber(value) == 1)
end, "ImperialDevKit.Enabled")

-- Server-console only by design; no remote net channel or arbitrary execution.
local function consoleOnly(callback)
    return function(ply, _, args)
        if IsValid(ply) then return end
        callback(args)
    end
end
concommand.Add("imperial_devkit_report", consoleOnly(function()
    print(string.format("[Imperial DevKit] Map: %s | Players: %d | Entities: %d | Lua memory: %.1f KB",
        game.GetMap(), #player.GetAll(), #ents.GetAll(), collectgarbage("count")))
    for _, row in ipairs(D.Snapshot()) do
        print(string.format("%s calls=%d avg=%.3fms peak=%.3fms total=%.3fms errors=%d",
            row.label, row.calls, row.average, row.peak, row.total, row.errors))
    end
end))
concommand.Add("imperial_devkit_hooks", consoleOnly(function()
    for _, row in ipairs(D.CountHooks()) do print(row.event .. ": " .. row.count) end
end))
concommand.Add("imperial_devkit_reset", consoleOnly(function() D.Reset() end))

concommand.Add("imperial_devkit_network", consoleOnly(function()
    for _,row in ipairs(D.NetworkSnapshot()) do
        print(string.format("%s %s messages=%d payload_bits=%d peak_bits=%d",row.direction,row.name,row.messages,row.bits,row.peak))
    end
end))
concommand.Add("imperial_devkit_network_reset",consoleOnly(function() D.ResetNetwork() end))
concommand.Add("imperial_devkit_entities",consoleOnly(function()
    local rows=D.EntityCounts(ents.GetAll(),function(e)
        if IsValid(e) then return e:GetClass() end
    end)
    for i=1,math.min(#rows,50) do
        print(string.format("%s: %d",rows[i].class,rows[i].count))
    end
end))
