-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Creative = {}
Tunnel.bindInterface("lb-phone",Creative)

if Config.Framework ~= "standalone" then
    return
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Connect",function(Passport,source)
    if Passport then
        TriggerClientEvent("lb-phone:connect",source)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport,source)
    if Passport then
        TriggerClientEvent("lb-phone:disconnect",source)
    end
end) 

function IsAdmin(source)
    local Passport = vRP.Passport(source)
    return Passport and vRP.HasGroup(Passport,"Admin",2) or false
end

---@param source number
---@return string | nil
function GetIdentifier(source)
    ---@diagnostic disable-next-line: param-type-mismatch
    local Passport = vRP.Passport(source)
    return Passport
end

---@param identifier string
---@return number?
function GetSourceFromIdentifier(identifier)
    local source = vRP.Source(identifier)
    return source
end

---@param source number
---@param itemName string
function HasItem(source, itemName)
    local Passport = vRP.Passport(source)

    if Passport and vRP.ConsultItem(Passport,itemName,1) then 
        return true 
    end
    return false
end

---Get a player's character name
---@param source number
---@return string # Firstname
---@return string # Lastname
function GetCharacterName(source)
    local Passport = vRP.Passport(source)

    if Passport then
        local identity = vRP.Identity(Passport)
        return identity.name, identity.name2
    end
    return GetPlayerName(source), ""
end


function Creative.PhoneItem()  
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.GetHealth(source) <= 101 then
        return false
    end
    
    if vRP.ConsultItem(Passport,"cellphone",1) then 
        if vRP.CheckDamaged("cellphone") then
            TriggerClientEvent("Notify",source,"alerta", "Aviso","Celular danificado.",5000)
            return false
        else
            return true 
        end
    else
        TriggerClientEvent("Notify",source,"erro","Error","Erro","Você precisa de um celular",5000,"notification")
        return false
    end
end

AddEventHandler("onResourceStart", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    Wait(1000) -- pequeno delay para garantir que vRP esteja carregado

    for _, playerSource in ipairs(GetPlayers()) do
        local Passport = vRP.Passport(tonumber(playerSource))
        if Passport then
            TriggerClientEvent("lb-phone:connect", tonumber(playerSource))
        end
    end
end)



function Creative.CheckItem()
    local source = source 
    local Passport = vRP.Passport(source)

    if not Passport then return false end

    local Inventory = vRP.Inventory(Passport)
    if not Inventory then return end

    for _, v in pairs(Inventory) do
        if v.item and string.find(v.item, "cellphone") then
            local itemName = v.item
            local isDamaged = vRP.CheckDamaged(itemName)

            if isDamaged then
                TriggerClientEvent("Notify",source,"erro","Erro","Telefone danificado",3000)
                return false        
            else
                return true
            end
        end
    end
    return false
end

function GetCharacterName(source)
    local Passport = vRP.Passport(source)
    if not Passport then
        return GetPlayerName(source), ""
    end

    local identity = vRP.Identity(Passport)
    if not identity then
        return GetPlayerName(source), ""
    end

    return identity.Name or "", identity.Lastname or ""
end

---Get the equipped phone number of a player
---@param source number
---@return string | nil phoneNumber
function GetEquippedPhoneNumber(source)
    print("^3[LB-PHONE DEBUG] GetEquippedPhoneNumber chamado para source: " .. tostring(source) .. "^0")
    
    local Passport = vRP.Passport(source)
    if not Passport then
        print("^1[LB-PHONE DEBUG] Passport não encontrado para source: " .. tostring(source) .. "^0")
        return nil
    end

    print("^3[LB-PHONE DEBUG] Passport encontrado: " .. tostring(Passport) .. "^0")

    -- Converter Passport para string pois o campo id na tabela é VARCHAR
    local Consult = vRP.Query("smartphone/Phone", { Passport = tostring(Passport) })
    
    print("^3[LB-PHONE DEBUG] Resultado da query: " .. json.encode(Consult) .. "^0")
    
    if Consult[1] and Consult[1]["phone_number"] then
        print("^2[LB-PHONE DEBUG] Número encontrado: " .. tostring(Consult[1]["phone_number"]) .. "^0")
        return Consult[1]["phone_number"]
    end

    print("^1[LB-PHONE DEBUG] Número de telefone não encontrado no banco de dados^0")
    return nil
end

---Get the source from a phone number
---@param phoneNumber string
---@return number | false source
function GetSourceFromNumber(phoneNumber)
    if not phoneNumber then
        return false
    end

    local Consult = vRP.Query("smartphone/GetPassport", { phone_number = phoneNumber })
    if Consult[1] and Consult[1]["Passport"] then
        local source = vRP.Source(tonumber(Consult[1]["Passport"]))
        return source or false
    end

    return false
end


-- Export para outros recursos usarem
exports('GetEquippedPhoneNumber', GetEquippedPhoneNumber)
exports('GetSourceFromNumber', GetSourceFromNumber)

-- Adicionar log quando o recurso iniciar
AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        print("^2[LB-PHONE] Funções customizadas carregadas:^0")
        print("  - GetEquippedPhoneNumber")
        print("  - GetSourceFromNumber")
        print("  - GetEmployees")
    end
end)
