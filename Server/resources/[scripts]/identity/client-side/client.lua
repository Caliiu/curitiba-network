local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

vSERVER = Tunnel.getInterface(GetCurrentResourceName())

local OpenIdentity = {}
local IdentityOpened = false

local SecondsIdentity = 0

RegisterKeyMapping("+identidade","Ver identidade","keyboard","f11")
RegisterCommand("+identidade",function()
	IdentityOpened = not IdentityOpened 

	if GetGameTimer() < SecondsIdentity then
		TriggerEvent("Notify","important","Aguarde alguns segundos antes de executar essa função novamente.")
		return
	end

	if IdentityOpened then 
		
		local serverInfos = vSERVER.PlayerIdentity()
		if serverInfos then 
			SendNUIMessage({ action = "open", infos = serverInfos })
			genereteProfilePicture()
		end
	else
		SecondsIdentity = GetGameTimer() + 2000
		SendNUIMessage({ action = "close"})
	end
end)

function genereteProfilePicture()
	CreateThread(function()
		local mugshot = RegisterPedheadshotTransparent(PlayerPedId())
		local timeout = GetGameTimer() + 5000
		while not IsPedheadshotReady(mugshot) do
			if GetGameTimer() > timeout then
				UnregisterPedheadshot(mugshot)
				return
			end
			Wait(50)
		end

		if mugshot and mugshot ~= 0 then
			SendNUIMessage({
				action = "generateMugshot",
				payload = GetPedheadshotTxdString(mugshot)
			})
		end

		Wait(1000)
		UnregisterPedheadshot(mugshot)
	end)
end

RegisterNetEvent("identity:updateCoins")
AddEventHandler("identity:updateCoins", function(coins)
	if IdentityOpened then
		SendNUIMessage({
			action = "updateCoins",
			coins = coins
		})
	end
end)