local D = ImperialDevKit
local enabled = CreateClientConVar("imperial_devkit_client_enabled", "0", true, false)
D.SetEnabled(enabled:GetBool())
cvars.AddChangeCallback("imperial_devkit_client_enabled", function(_, _, value)
    D.SetEnabled(tonumber(value) == 1)
end, "ImperialDevKit.ClientEnabled")

local frame
concommand.Add("imperial_devkit", function()
    if IsValid(frame) then frame:Remove() end
    frame = vgui.Create("DFrame")
    frame:SetSize(math.min(780, ScrW() - 24), math.min(480, ScrH() - 24))
    frame:Center()
    frame:SetTitle("Imperial DevKit | Local client diagnostics")
    frame:MakePopup()
    local top = vgui.Create("DLabel", frame)
    top:Dock(TOP)
    top:SetTall(30)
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
    refresh()
end)
