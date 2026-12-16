if SERVER then
    AddCSLuaFile("imperial_devkit/sh_metrics.lua")
    AddCSLuaFile("imperial_devkit/cl_panel.lua")
end
include("imperial_devkit/sh_metrics.lua")
if SERVER then
    include("imperial_devkit/sv_diagnostics.lua")
else
    include("imperial_devkit/cl_panel.lua")
end
