-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
Proxy = module("lib/Proxy")
Tunnel = module("lib/Tunnel")
vRPC = Tunnel.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vRP = {}
tvRP = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- TUNNER/PROXY
-----------------------------------------------------------------------------------------------------------------------------------------
Proxy.addInterface("vRP",vRP)
Tunnel.bindInterface("vRP",tvRP)
DEVICE = Tunnel.getInterface("device")
MEMORY = Tunnel.getInterface("memory")
REQUEST = Tunnel.getInterface("request")
TASKBAR = Tunnel.getInterface("taskbar")
SURVIVAL = Tunnel.getInterface("survival")
SAFECRACK = Tunnel.getInterface("safecrack")
LETTERGAME = Tunnel.getInterface("lettergame")
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSERVERSTART
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	SetMapName(ServerName)
	SetGameType(ServerName)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARINVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ClearInventory(Passport,Ignore)
	local Passport = parseInt(Passport)
	local Inventory = vRP.Inventory(Passport)

	exports.inventory:CleanWeapons(Passport)
	TriggerEvent("DebugWeapons",Passport)
	TriggerEvent("DebugObjects",Passport)

	for _,v in pairs(Inventory) do
		if not BlockDelete(v.item) then
			vRP.RemoveItem(Passport,v.item,v.amount)
		end
	end

	if not Ignore then
		local Weight = 50
		for Permission,Multiplier in pairs({ Ouro = 25, Prata = 15, Bronze = 5 }) do
			if vRP.HasService(Passport,Permission) then
				Weight = Weight - Multiplier
			end
		end

		if Weight > 0 then
			vRP.UpgradeWeight(Passport,Weight,"-")
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- USERPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.UserPhone(Phone)
	return vRP.Query("characters/Phone",{ Phone = Phone })[1] or false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GENERATEPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
function GeneratePhone()
	local Phone = ""
	local Passport = nil

	repeat
		Phone = GenerateString("DDD-DDD")
		Passport = vRP.UserPhone(Phone)
	until not Passport

	return Phone
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PHONE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Phone(Passport)
    local PhoneNumber = "Inativo"
    local source = vRP.Source(Passport)

    if Characters[source] and Characters[source]["Phone"] then
        PhoneNumber = Characters[source]["Phone"]
    else
        if UsingLB then
            local Consult = vRP.Query("smartphone/Phone", { Passport = Passport })
            if Consult[1] and Consult[1]["phone_number"] then
                PhoneNumber = Consult[1]["phone_number"]

                if Characters[source] then
                    Characters[source]["Phone"] = PhoneNumber
                end
            end
        else
            local Query = vRP.Query("characters/Person", { Passport = Passport })
            if Query[1] and Query[1]["Phone"] then
                PhoneNumber = Query[1]["Phone"]

                if Characters[source] then
                    Characters[source]["Phone"] = PhoneNumber
                end
            else
                PhoneNumber = GeneratePhone()
                vRP.Query("characters/UpdatePhone", { Passport = Passport, Phone = PhoneNumber })
            end
        end
    end

    if UsingLB and PhoneNumber ~= "Inativo" then
        -- PhoneNumber = exports["lb-phone"]:FormatNumber(PhoneNumber)
    end

    return PhoneNumber
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEANPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.CleanPhone(Passport)
	local PhoneNumber = false
	local Consult = vRP.Query("smartphone/Phone",{ Passport = Passport })
	if Consult[1] and Consult[1]["phone_number"] then
		PhoneNumber = Consult[1]["phone_number"]
	end

	return PhoneNumber
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Request(source,Title,Message)
	return REQUEST.Function(source,Title,Message)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Revive(source,Health)
	return SURVIVAL.Revive(source,Health)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.TASK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Task(source,Amount,Speed)
	return TASKBAR.Task(source,Amount,Speed)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.MEMORY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Memory(source)
	return MEMORY.Memory(source)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.SAFECRACK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Safecrack(source,Number)
	return SAFECRACK.Safecrack(source,Number)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.DEVICE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Device(source,Seconds)
    return DEVICE.Device(source,Seconds)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP.LETTERGAME
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.LetterGame(source,Duration,Speed)
    return LETTERGAME.LetterGame(source,Duration,Speed)
end