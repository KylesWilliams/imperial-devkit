local D = ImperialDevKit
local enabled = CreateClientConVar("imperial_devkit_client_enabled", "0", true, false)
D.SetEnabled(enabled:GetBool())
cvars.AddChangeCallback("imperial_devkit_client_enabled", function(_, _, value)
    D.SetEnabled(tonumber(value) == 1)
end, "ImperialDevKit.ClientEnabled")

local frame
local samples=D.NewSampleWindow(600)
hook.Add("Think","ImperialDevKit.FrameSamples",function()
    if D.Enabled and IsValid(frame) and frame:IsVisible() then
        samples:push(RealFrameTime()*1000)
    end
end)
concommand.Add("imperial_devkit", function()
    if IsValid(frame) then frame:Remove() end
    frame = vgui.Create("DFrame")
    frame:SetSize(math.min(780, ScrW() - 24), math.min(480, ScrH() - 24))
    frame:Center()
    frame:SetTitle("Imperial DevKit | Local client diagnostics")
    frame:MakePopup()
    local top = vgui.Create("DLabel", frame)
    top:Dock(TOP)
    top:SetTall(52)
    top:SetWrap(true)
    local list = vgui.Create("DListView", frame)
    list:Dock(FILL)
    list:AddColumn("Label")
    list:AddColumn("Calls")
    list:AddColumn("Avg ms")
    list:AddColumn("Peak ms")
    list:AddColumn("Total ms")
    list:AddColumn("Errors")
    local function refresh()
        top:SetText(string.format("Instrumentation: %s | FPS: %.0f | Lua memory: %.0f KB",
            D.Enabled and "ON" or "OFF", 1 / math.max(RealFrameTime(), 0.00001), collectgarbage("count")))
        local stats=samples:summary()
        if stats.count>0 then
            top:SetText(top:GetText()..string.format("\nLast %d sampled frames: mean %.2fms | P95 %.2fms | P99 %.2fms",stats.count,stats.mean,stats.p95,stats.p99))
        end
        list:Clear()
        for _, row in ipairs(D.Snapshot()) do
            list:AddLine(row.label, row.calls, string.format("%.3f", row.average),
                string.format("%.3f", row.peak), string.format("%.3f", row.total), row.errors)
        end
    end
    local button = vgui.Create("DButton", frame)
    button:Dock(BOTTOM)
    button:SetText("Refresh local metrics")
    button.DoClick = refresh
    local clear = vgui.Create("DButton",frame)
    clear:Dock(BOTTOM)
    clear:SetText("Reset frame samples")
    clear.DoClick=function() samples:reset(); refresh() end
    local nextRefresh=0
    frame.Think=function()
        if frame:IsVisible() and RealTime()>=nextRefresh then
            nextRefresh=RealTime()+2
            refresh()
        end
    end
    refresh()
end)
