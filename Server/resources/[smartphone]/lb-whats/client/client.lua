local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local vSERVER = Tunnel.getInterface(GetCurrentResourceName())

local APP_IDENTIFIER = "whatsapp"
local APP_NAME = "WhatsApp"
local APP_DESCRIPTION = "Mensagens instantâneas"
local APP_DEVELOPER = "mTT"
local APP_DEFAULT = true

while GetResourceState("lb-phone") ~= "started" do
    Wait(500)
end

Wait(1000)

local url = GetResourceMetadata(GetCurrentResourceName(), "ui_page", 0)

local function AddApp()
    local added, errorMessage = exports["lb-phone"]:AddCustomApp({
        identifier = APP_IDENTIFIER,
        name = APP_NAME,
        description = APP_DESCRIPTION,
        developer = APP_DEVELOPER,
        defaultApp = APP_DEFAULT,
        size = 59812,
        ui = url:find("http") and url or GetCurrentResourceName() .. "/" .. url,
        icon = url:find("http") and url .. "/public/images/icon.png" or "https://cfx-nui-" .. GetCurrentResourceName() .. "/ui/dist/images/icon.png",

        fixBlur = true,
        onClose = function()
        end
    })

end

AddApp()

AddEventHandler("onResourceStart", function(resource)
    if resource == "lb-phone" then
        AddApp()
    end
end)

RegisterNUICallback("auth:validateAccess", function(_, cb)
    local result = vSERVER.validateAccess()
    cb(result or { success = false, error = "Erro ao validar acesso" })
end)

RegisterNUICallback("app:getUserPhone", function(_, cb)
    local result = vSERVER.getUserPhone()
    cb(result or { phone = "" })
end)

RegisterNUICallback("app:getContacts", function(_, cb)
    local result = vSERVER.getContacts()
    cb(result or { contacts = {} })
end)

RegisterNUICallback("app:getConversations", function(_, cb)
    local result = vSERVER.getConversations()
    cb(result or { conversations = {} })
end)

RegisterNUICallback("app:getMessages", function(data, cb)
    local result = vSERVER.getMessages(data)
    cb(result or { messages = {} })
end)

RegisterNUICallback("app:markMessagesAsRead", function(data, cb)
    local result = vSERVER.markMessagesAsRead(data)
    cb(result or { success = false })
end)

RegisterNUICallback("app:markAllAsRead", function(_, cb)
    local result = vSERVER.markAllAsRead()
    cb(result or { success = false })
end)

RegisterNUICallback("app:updateFavourite", function(data, cb)
    local result = vSERVER.updateFavourite(data)
    cb(result or { success = false })
end)

RegisterNUICallback("app:addContact", function(data, cb)
    local success = false
    local errorMsg = nil
    
    if not data.number or not data.firstname then
        cb({ success = false, error = "Número e nome são obrigatórios" })
        return
    end
    
    local contactData = {
        number = data.number,
        firstname = data.firstname,
        lastname = data.lastname or nil,
        avatar = data.avatar or nil,
        email = data.email or nil,
        address = data.address or nil
    }
    
    local result = exports["lb-phone"]:AddContact(contactData)
    
    if result then
        success = true
    else
        errorMsg = "Erro ao adicionar contato"
    end
    
    cb({ success = success, error = errorMsg })
end)

RegisterNUICallback("app:sendMessage", function(data, cb)
    local result = vSERVER.sendMessage(data)
    cb(result or { success = false, error = "Erro ao enviar mensagem" })
end)

RegisterNUICallback("app:deleteConversation", function(data, cb)
    local result = vSERVER.deleteConversation(data)
    cb(result or { success = false, error = "Erro ao excluir conversa" })
end)

RegisterNUICallback("app:createGroup", function(data, cb)
    local result = vSERVER.createGroup(data)
    cb(result or { success = false, error = "Erro ao criar grupo" })
end)

RegisterNUICallback("app:getGroupInfo", function(data, cb)
    local result = vSERVER.getGroupInfo(data)
    cb(result or { success = false, error = "Erro ao buscar informações do grupo" })
end)

RegisterNUICallback("app:leaveGroup", function(data, cb)
    local result = vSERVER.leaveGroup(data)
    cb(result or { success = false, error = "Erro ao sair do grupo" })
end)

RegisterNUICallback("app:deleteGroup", function(data, cb)
    local result = vSERVER.deleteGroup(data)
    cb(result or { success = false, error = "Erro ao excluir grupo" })
end)

RegisterNUICallback("app:addMemberToGroup", function(data, cb)
    local result = vSERVER.addMemberToGroup(data)
    cb(result or { success = false, error = "Erro ao adicionar membro" })
end)

RegisterNUICallback("app:removeMemberFromGroup", function(data, cb)
    local result = vSERVER.removeMemberFromGroup(data)
    cb(result or { success = false, error = "Erro ao remover membro" })
end)

RegisterNUICallback("app:updateGroupName", function(data, cb)
    local result = vSERVER.updateGroupName(data)
    cb(result or { success = false, error = "Erro ao atualizar nome do grupo" })
end)

RegisterNUICallback("app:promoteToAdmin", function(data, cb)
    local result = vSERVER.promoteToAdmin(data)
    cb(result or { success = false, error = "Erro ao promover membro" })
end)

RegisterNUICallback("app:removeAdmin", function(data, cb)
    local result = vSERVER.removeAdmin(data)
    cb(result or { success = false, error = "Erro ao remover administrador" })
end)

RegisterNetEvent("whatsapp:newMessage", function(messageData)
    if not messageData then
        return
    end
    local nuiMessage = {
        type = "whatsapp:newMessage",
        data = messageData
    }
    local success, error = exports["lb-phone"]:SendCustomAppMessage("whatsapp", nuiMessage)
    if not success then
        SendNUIMessage(nuiMessage)
    end
end)

RegisterNetEvent("whatsapp:conversationUpdated", function(conversationData)
    local nuiMessage = {
        type = "whatsapp:conversationUpdated",
        data = conversationData
    }
    local success, error = exports["lb-phone"]:SendCustomAppMessage("whatsapp", nuiMessage)
    if not success then
        SendNUIMessage(nuiMessage)
    end
end)

RegisterNetEvent("whatsapp:messagesRead", function(data)
    if not data then
        return
    end
    local nuiMessage = {
        type = "whatsapp:messagesRead",
        data = data
    }
    local success, error = exports["lb-phone"]:SendCustomAppMessage("whatsapp", nuiMessage)
    if not success then
        SendNUIMessage(nuiMessage)
    end
end)

RegisterNetEvent("whatsapp:groupCreated", function(data)
    if not data then
        return
    end
    local nuiMessage = {
        type = "whatsapp:groupCreated",
        data = data
    }
    local success, error = exports["lb-phone"]:SendCustomAppMessage("whatsapp", nuiMessage)
    if not success then
        SendNUIMessage(nuiMessage)
    end
end)

-- Callback para fechar o telefone quando ESC é pressionado no frontend
RegisterNUICallback("app:closeApp", function(_, cb)
    if exports["lb-phone"] and exports["lb-phone"].ToggleOpen then
        exports["lb-phone"]:ToggleOpen(false)
    end
    cb({ success = true })
end)
