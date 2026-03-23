-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

vSERVER = Tunnel.getInterface("lb-phone")


if Config.Framework ~= "standalone" then
    return
end

while not NetworkIsSessionStarted() do
    Wait(500)
end


RegisterNetEvent("lb-phone:connect")
AddEventHandler("lb-phone:connect",function(source)
    FrameworkLoaded = true
end)

RegisterNetEvent("lb-phone:disconnect")
AddEventHandler("lb-phone:disconnect",function(source)
    LogOut()
end)
