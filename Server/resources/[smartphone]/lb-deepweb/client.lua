local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

src = {}
Tunnel.bindInterface(GetCurrentResourceName(), src)
vSERVER = Tunnel.getInterface(GetCurrentResourceName())

local identifier = "lb-app-deepweb"

while GetResourceState("lb-phone") ~= "started" do
    Wait(500)
end

-- ====================================
-- CONFIGURAÇÃO DO APP
-- ====================================

local function addApp()
    while GetResourceState("lb-phone") ~= "started" do
        Wait(500)
    end
    local function findExport()
        local names = { "AddCustomApp", "RegisterCustomApp", "RegisterApp", "AddApp", "InstallCustomApp" }
        for i = 1, #names do
            local n = names[i]
            if exports and exports["lb-phone"] then
                local ok, fn = pcall(function()
                    return exports["lb-phone"][n]
                end)
                if ok and type(fn) == "function" then
                    return n
                end
            end
        end
        return nil
    end
    local tried = 0
    local exportName
    for i = 1, 60 do
        exportName = findExport()
        if exportName then break end
        Wait(500)
    end
    local appConfig = {
        identifier = identifier,
        id = identifier,
        appId = identifier,
        name = "Deep Web",
        description = "Mercado e recrutamentos anônimos",
        developer = "Anonymous",
        defaultApp = true,
        size = 75000,
        images = {
            "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/screenshot-light.png",
            "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/screenshot-dark.png"
        },
        -- ui = "http://localhost:3000", -- Descomente para desenvolvimento
        ui = GetCurrentResourceName() .. "/ui/dist/index.html",
        icon = "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/icon.png",
        fixBlur = true
    }
    local added, errorMessage
    if exportName then
        -- 1) Tenta assinatura (config)
        local ok1, r1, r2 = pcall(function()
            return exports["lb-phone"][exportName](appConfig)
        end)
        if ok1 and r1 ~= false then
            added, errorMessage = r1, r2
        else
            -- 2) Se falhar por falta de identifier, tenta (identifier, config)
            local ok2, rr1, rr2 = pcall(function()
                return exports["lb-phone"][exportName](identifier, appConfig)
            end)
            if ok2 then
                added, errorMessage = rr1, rr2
            else
                added, errorMessage = false, "Falha ao chamar export: " .. tostring(exportName)
            end
        end
    else
        added, errorMessage = false, "Nenhum export compatível encontrado no lb-phone"
    end

    if not added then
        print("^1[Deep Web]^0 Erro ao adicionar app:", errorMessage)
    else
        print("^2[Deep Web]^0 App adicionado com sucesso!")
    end
end

addApp()

AddEventHandler("onResourceStart", function(resource)
    if resource == "lb-phone" then
        CreateThread(addApp)
    end
end)

-- ====================================
-- CALLBACKS NUI → CLIENT → SERVER
-- ====================================

-- Obter anúncios
RegisterNUICallback("getAds", function(data, cb)
    local category = data.category or "mercado"
    
    -- Solicitar anúncios ao servidor
    local response = vSERVER.getAds(category)
    
    -- Resposta temporária (será atualizada pelo evento)
    cb(response)
end)

-- Adicionar anúncio
RegisterNUICallback("addAd", function(data, cb)
    local response = vSERVER.addAd(data) -- Atualiza anúncios após adicionar um novo
    cb(response)
    if response and response.success == false and response.message then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "error", text = tostring(response.message) })
    elseif response and response.success == true then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "success", text = "Anúncio publicado" })
    end
end)

-- Aliases de compatibilidade para builds diferentes da UI
RegisterNUICallback("submitAd", function(data, cb)
    local response = vSERVER.addAd(data)
    cb(response)
    if response and response.success == false and response.message then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "error", text = tostring(response.message) })
    elseif response and response.success == true then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "success", text = "Anúncio publicado" })
    end
end)
RegisterNUICallback("createAd", function(data, cb)
    local response = vSERVER.addAd(data)
    cb(response)
    if response and response.success == false and response.message then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "error", text = tostring(response.message) })
    elseif response and response.success == true then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "success", text = "Anúncio publicado" })
    end
end)
RegisterNUICallback("publishAd", function(data, cb)
    local response = vSERVER.addAd(data)
    cb(response)
    if response and response.success == false and response.message then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "error", text = tostring(response.message) })
    elseif response and response.success == true then
        exports["lb-phone"]:SendCustomAppMessage(identifier, { type = "toast", level = "success", text = "Anúncio publicado" })
    end
end)

-- Obter telefone do anunciante
RegisterNUICallback("getAdvertiserPhone", function(data, cb)
    local response = vSERVER.getAdvertiserPhone(data.userId)
    
    -- if response.success then
    --     exports["lb-phone"]:CloseApp()
    --     exports["lb-phone"]:OpenApp("Messages")
    -- end
    
    cb(response)
end)

-- ====================================
-- EVENTOS SERVER → CLIENT → NUI
-- ====================================



-- Limpar cache
RegisterNetEvent("deepweb:clearCache")
AddEventHandler("deepweb:clearCache", function()
    exports["lb-phone"]:SendCustomAppMessage(identifier, {
        type = "clearCache"
    })
end)


src.getPhoneNumber = function()
    return exports["lb-phone"]:GetEquippedPhoneNumber()
end
