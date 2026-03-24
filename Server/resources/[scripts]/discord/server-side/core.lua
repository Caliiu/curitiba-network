-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Avatar = {}
local DiscordToken = ""
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCORD
-----------------------------------------------------------------------------------------------------------------------------------------
local Discord = {
	Connect = "https://ptb.discord.com/api/webhooks/1485974251193372795/a0ROd9CdBZctjBQGd6A5pC-xFGDLkgNJv4PEhU7pBHoO2TYgTb_jzO5O99YY8TgR_wQF",
	Disconnect = "https://ptb.discord.com/api/webhooks/1485983172616388780/u3RZNV6FT3QNKtxU24l1iqYih4eq8O5KJqFggw7zQmKvRLh87f2O0Y3Ncr1Z83paV0CQ",
	Airport = "https://ptb.discord.com/api/webhooks/1485983374731382884/1R0SfRsvmqTER6K4EZvBIhOzLLZKpf2Fw3jo2yIN24Q0xzSJIrhEdOwsrGANGyiXf4Zr",
	Deaths = "https://ptb.discord.com/api/webhooks/1485984468694208553/-4rwTL_1KBGVHMRbHt09V3XbnLtpQEpKUvxag15IpPy6X79h6IYuDfsjf5oYHu8ckm0L",
	Gemstone = "https://ptb.discord.com/api/webhooks/1485984639842779207/uEq8PEfwyQCsNLkve-_1hp0j2_lDySc8VfncQsFLA1Jr2bqF_ZdcTI6nJ5j_ANkanYWH",
	Rename = "https://ptb.discord.com/api/webhooks/1485984790518960199/6m-3BFUvPpIEntNEBhgwtjtmgXzk71btgqQESmHwrYcokTFBSdxQ2CFtD2YpkPybEfGA",
	Roles = "https://ptb.discord.com/api/webhooks/1485984916624900196/O6haTFGcxXjwInJ7us-Ex1pg5nlzpWZ_W1TiMSciCBZJEvpjRoYQKnwgBkRe4USsuDBf",
	Weaponskins = "https://ptb.discord.com/api/webhooks/",
	Marketplace = "https://ptb.discord.com/api/webhooks/",
	Shopping = "https://ptb.discord.com/api/webhooks/",
	Boxes = "https://ptb.discord.com/api/webhooks/",
	Battlepass = "https://ptb.discord.com/api/webhooks/",
	Hackers = "https://ptb.discord.com/api/webhooks/",
	Skin = "https://ptb.discord.com/api/webhooks/",
	ClearInv = "https://ptb.discord.com/api/webhooks/",
	Dima = "https://ptb.discord.com/api/webhooks/",
	God = "https://ptb.discord.com/api/webhooks/",
	Item = "https://ptb.discord.com/api/webhooks/",
	Delete = "https://ptb.discord.com/api/webhooks/",
	Kick = "https://ptb.discord.com/api/webhooks/",
	Ban = "https://ptb.discord.com/api/webhooks/",
	Group = "https://ptb.discord.com/api/webhooks/",
	AddCar = "https://ptb.discord.com/api/webhooks/",
	Print = "https://ptb.discord.com/api/webhooks/",
	Permissions = "https://ptb.discord.com/api/webhooks/",
	Sprays = "https://ptb.discord.com/api/webhooks/",
	Daily = "https://ptb.discord.com/api/webhooks/",
	Premium = "https://ptb.discord.com/api/webhooks/",
	Chest = "https://ptb.discord.com/api/webhooks/",
	Propertys = "https://ptb.discord.com/api/webhooks/",
	Crons = "https://ptb.discord.com/api/webhooks/",
	Races = "https://ptb.discord.com/api/webhooks/",
	Pdm = "https://ptb.discord.com/api/webhooks/",
	Announces = "https://ptb.discord.com/api/webhooks/",
	Inspect = "https://ptb.discord.com/api/webhooks/",
	Money = "https://ptb.discord.com/api/webhooks/",
	CleanPrison = "https://ptb.discord.com/api/webhooks/"
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- EMBED
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Embed",function(Hook,Message,source)
	PerformHttpRequest(Discord[Hook],function() end,"POST",json.encode({
		username = ServerName,
		avatar_url = ServerAvatar,
		embeds = {
			{
				color = 40021,
				description = Message,
				footer = {
					icon_url = ServerAvatar,
					text = os.date("%d/%m/%Y %H:%M:%S")
				}
			}
		}
	}),{ ["Content-Type"] = "application/json" })

	if source then
		TriggerClientEvent("megazord:Screenshot",source,Discord[Hook])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONTENT
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Content",function(Hook,Message)
	PerformHttpRequest(Discord[Hook],function() end,"POST",json.encode({
		username = ServerName,
		content = Message
	}),{ ["Content-Type"] = "application/json" })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Webhook",function(Hook)
	return Discord[Hook] or ""
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- AVATAR
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Avatar",function(Passport)
	return Avatar[Passport]
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Connect",function(Passport,source)
	local Consult = vRP.AccountInformation(Passport,"Discord")
	if Passport and Consult and Consult ~= 0 then
		PerformHttpRequest("https://discord.com/api/users/"..Consult,function(Return,Response)
			if Return == 200 then
				local Result = json.decode(Response)
				if Result and Result.avatar then
					Avatar[Passport] = "https://cdn.discordapp.com/avatars/"..Consult.."/"..Result.avatar..".png"
				end
			end
		end,"GET","",{ Authorization = "Bot "..DiscordToken })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if Avatar[Passport] then
		Avatar[Passport] = nil
	end
end)