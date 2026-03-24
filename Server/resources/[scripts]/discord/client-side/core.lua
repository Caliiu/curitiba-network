-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP:ACTIVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("vRP:Active")
AddEventHandler("vRP:Active",function(Passport,Name)
	SetDiscordAppId(1464267050020241440)
	SetDiscordRichPresenceAsset("logo")
	SetRichPresence("#"..Passport.." "..Name)
	SetDiscordRichPresenceAssetText("Curitiba Network")
	SetDiscordRichPresenceAssetSmall("cwb")
	SetDiscordRichPresenceAssetSmallText("Tema Paraná")
	SetDiscordRichPresenceAction(0,"Discord","https://discord.gg/embreve")
end)