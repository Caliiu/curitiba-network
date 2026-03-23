local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local vSERVER = Tunnel.getInterface(GetCurrentResourceName())

-- Configurações do app
local APP_IDENTIFIER = "pmesp"
local APP_NAME = "PMESP"
local APP_DESCRIPTION = "Uso restrito da Polícia Militar"
local APP_DEVELOPER = "mTT"
local APP_DEFAULT = false

while GetResourceState("lb-phone") ~= "started" do
    Wait(500)
end

Wait(1000) -- wait for the AddCustomApp export to exist

local url = GetResourceMetadata(GetCurrentResourceName(), "ui_page", 0)

local function AddApp()
    local added, errorMessage = exports["lb-phone"]:AddCustomApp({
        identifier = APP_IDENTIFIER, -- unique app identifier

        name = APP_NAME,
        description = APP_DESCRIPTION,
        developer = APP_DEVELOPER,

        defaultApp = APP_DEFAULT, -- should the app be installed by default? this also means that you can't uninstall it
        size = 59812, -- the app size in kb
        -- price = 0, -- OPTIONAL: require players to pay for the app with in-game money to download it

        -- images = { -- OPTIONAL array of screenshots of the app, used for showcasing the app
        --     "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/screenshot-light.png",
        --     "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/screenshot-dark.png"
        -- },

        ui = url:find("http") and url or GetCurrentResourceName() .. "/" .. url,
        icon = url:find("http") and url .. "/public/appicon.png" or "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/appicon.png",

        fixBlur = true,

        onClose = function()
            -- Limpar recursos quando o app fechar
        end
    })

    if not added then
        print("Could not add app:", errorMessage)
    end
end

AddApp()

AddEventHandler("onResourceStart", function(resource)
    if resource == "lb-phone" then
        AddApp()
    end
end)

-- Callbacks NUI
RegisterNUICallback("auth:validateAccess", function(_, cb)
    local result = vSERVER.validateAccess()
    cb(result or { success = false, error = "Erro ao validar acesso" })
end)

RegisterNUICallback("auth:createProfile", function(data, cb)
    local ok, res = pcall(function()
        return vSERVER.createProfile(data or {})
    end)
    cb(res or { success = false, error = "Falha ao criar perfil" })
end)

RegisterNUICallback("auth:createAdminProfile", function(data, cb)
    local ok, res = pcall(function()
        return vSERVER.createAdminProfile(data or {})
    end)
    cb(res or { success = false, error = "Falha ao criar admin" })
end)

RegisterNUICallback("auth:login", function(data, cb)
    local ok, res = pcall(function()
        return vSERVER.login(data or {})
    end)
    cb(res or { success = false, error = "Falha no login" })
end)
RegisterNUICallback("rg:searchRG", function(data, cb)
    local result = vSERVER.searchRG(data.suspectID)
    cb(result or {})
end)

RegisterNUICallback("app:getUserName", function(_, cb)
    local userName = vSERVER.getUserName()
    cb(userName and { name = userName } or {})
end)

RegisterNUICallback("vehicles:searchVehicle", function(data, cb)
    local result = vSERVER.searchVehicle(data.plate)
    cb(result or {})
end)

RegisterNUICallback("cnh:searchCNH", function(data, cb)
    local result = vSERVER.searchCNH(data.suspectID)
    cb(result or false)
end)

RegisterNUICallback("stolen:getStolenVehicles", function(_, cb)
    local result = vSERVER.getStolenVehicles()
    cb(result or {})
end)
