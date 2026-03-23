local Tunnel = module("vrp","lib/Tunnel")
local Proxy  = module("vrp","lib/Proxy")
local vRP    = Proxy.getInterface("vRP")

local RESOURCE = GetCurrentResourceName()

local API = {}
Tunnel.bindInterface(RESOURCE, API)

--[[
    Função utilitária: valida formato de número de telefone simples.
]]
local function isValidPhone(phone)
    if type(phone) ~= "string" and type(phone) ~= "number" then return false end
    phone = tostring(phone)
    if #phone < 3 or #phone > 20 then return false end
    if not phone:match("^%+?%d+$") then return false end
    return true
end

--[[
    Função utilitária: limita e higieniza strings para evitar abuso.
]]
local function sanitize(str, maxLen)
    if type(str) ~= "string" then return "" end
    str = str:gsub("%z", ""):gsub("[%c]", ""):gsub("[\1-\31]", "")
    if maxLen and #str > maxLen then
        str = str:sub(1, maxLen)
    end
    return str
end

--[[
    Mapeamento telefone -> source para notificações em tempo real.
]]
local phoneToSource = {}

local function getUserId(src)
    return vRP.getUserId(src)
end

--[[
    Obtém o telefone do jogador.
    Prioriza identidade do vRP; se não existir, tenta export do lb-phone.
]]
local function getPlayerPhone(src)
    local user_id = getUserId(src)
    if not user_id then return nil end

    local identity = vRP.getUserIdentity(user_id)
    if identity and identity.phone and isValidPhone(identity.phone) then
        return tostring(identity.phone)
    end

    local ok, phone = pcall(function()
        if exports and exports["lb-phone"] and exports["lb-phone"].GetPhoneNumber then
            return exports["lb-phone"]:GetPhoneNumber(src)
        end
    end)
    if ok and phone and isValidPhone(phone) then
        return tostring(phone)
    end

    -- fallback: usa user_id como identificador, garantindo funcionamento básico
    return tostring(user_id)
end

--[[
    Atualiza cache de mapeamento quando o jogador entra.
]]
AddEventHandler("playerJoining", function(src)
    local phone = getPlayerPhone(src)
    if phone then
        phoneToSource[phone] = src
    end
end)

--[[
    Remove cache de mapeamento quando o jogador sai.
]]
AddEventHandler("playerDropped", function(_, src)
    if not src then src = source end
    for phone, s in pairs(phoneToSource) do
        if s == src then
            phoneToSource[phone] = nil
            break
        end
    end
end)

--[[
    Inicializa as tabelas de banco de dados necessárias.
]]
CreateThread(function()
    -- oxmysql disponível via fxmanifest
    if not MySQL or not MySQL.query then
        print(("^1[%s]^7 oxmysql não encontrado. Verifique dependências no fxmanifest.lua."):format(RESOURCE))
        return
    end

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS whatsapp_conversations (
            id              INT AUTO_INCREMENT PRIMARY KEY,
            type            ENUM('direct','group') NOT NULL,
            name            VARCHAR(80) NULL,
            created_by      VARCHAR(32) NOT NULL,
            created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            unique_direct   VARCHAR(80) UNIQUE NULL
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS whatsapp_participants (
            conversation_id INT NOT NULL,
            phone           VARCHAR(32) NOT NULL,
            role            ENUM('member','admin') DEFAULT 'member',
            hidden          TINYINT(1) DEFAULT 0,
            joined_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (conversation_id, phone),
            CONSTRAINT fk_wp_conv FOREIGN KEY (conversation_id) REFERENCES whatsapp_conversations(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS whatsapp_messages (
            id              BIGINT AUTO_INCREMENT PRIMARY KEY,
            conversation_id INT NOT NULL,
            sender_phone    VARCHAR(32) NOT NULL,
            content         TEXT NOT NULL,
            created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            CONSTRAINT fk_wm_conv FOREIGN KEY (conversation_id) REFERENCES whatsapp_conversations(id) ON DELETE CASCADE,
            INDEX idx_wm_conv_created (conversation_id, created_at)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS whatsapp_reads (
            message_id  BIGINT NOT NULL,
            phone       VARCHAR(32) NOT NULL,
            read_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (message_id, phone),
            CONSTRAINT fk_wr_msg FOREIGN KEY (message_id) REFERENCES whatsapp_messages(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    MySQL.query([[
        CREATE TABLE IF NOT EXISTS whatsapp_favourites (
            conversation_id INT NOT NULL,
            phone           VARCHAR(32) NOT NULL,
            is_favourite    TINYINT(1) DEFAULT 0,
            PRIMARY KEY (conversation_id, phone),
            CONSTRAINT fk_wf_conv FOREIGN KEY (conversation_id) REFERENCES whatsapp_conversations(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]])

    print(("^2[%s]^7 Tabelas do WhatsApp verificadas/criadas."):format(RESOURCE))
end)

--[[
    Valida acesso ao app.
]]
function API.validateAccess()
    local src = source
    local user_id = getUserId(src)
    if not user_id then
        return { success = false, error = "Acesso negado" }
    end
    return { success = true }
end

--[[
    Retorna o número de telefone do usuário.
]]
function API.getUserPhone()
    local src = source
    local phone = getPlayerPhone(src)
    return { phone = phone or "" }
end

--[[
    Obtém contatos a partir do lb-phone, quando disponível.
]]
function API.getContacts()
    local src = source
    local contacts = {}
    local ok, result = pcall(function()
        if exports and exports["lb-phone"] and exports["lb-phone"].GetContacts then
            return exports["lb-phone"]:GetContacts(src)
        end
    end)
    if ok and type(result) == "table" then
        contacts = result
    end
    return { contacts = contacts }
end

--[[
    Helper: obtém ou cria conversa direta para dois telefones (ordem agnóstica).
]]
local function getOrCreateDirectConversation(a, b)
    if not (isValidPhone(a) and isValidPhone(b)) then return nil end
    local p1, p2 = tostring(a), tostring(b)
    if p1 > p2 then p1, p2 = p2, p1 end
    local key = ("%s|%s"):format(p1, p2)

    local rows = MySQL.query.await("SELECT id FROM whatsapp_conversations WHERE unique_direct = ?", { key })
    local convId
    if rows and rows[1] then
        convId = rows[1].id
    else
        convId = MySQL.insert.await("INSERT INTO whatsapp_conversations (type, created_by, unique_direct) VALUES ('direct', ?, ?)", { p1, key })
        if not convId then return nil end
        MySQL.insert.await("INSERT IGNORE INTO whatsapp_participants (conversation_id, phone, role) VALUES (?, ?, 'member')", { convId, p1 })
        MySQL.insert.await("INSERT IGNORE INTO whatsapp_participants (conversation_id, phone, role) VALUES (?, ?, 'member')", { convId, p2 })
    end
    return convId
end

--[[
    Retorna as conversas do usuário com último preview e contagem de não lidas.
]]
function API.getConversations()
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then
        return { conversations = {} }
    end

    local conversations = MySQL.query.await([[
        SELECT c.id, c.type, c.name, c.updated_at,
               p.hidden,
               IFNULL(f.is_favourite, 0) AS is_favourite,
               (SELECT m.content FROM whatsapp_messages m WHERE m.conversation_id = c.id ORDER BY m.created_at DESC, m.id DESC LIMIT 1) AS last_message,
               (SELECT COUNT(*) FROM whatsapp_messages m
                 LEFT JOIN whatsapp_reads r ON r.message_id = m.id AND r.phone = ?
                 WHERE m.conversation_id = c.id AND m.sender_phone <> ? AND r.message_id IS NULL) AS unread_count
        FROM whatsapp_conversations c
        INNER JOIN whatsapp_participants p ON p.conversation_id = c.id AND p.phone = ?
        LEFT JOIN whatsapp_favourites f ON f.conversation_id = c.id AND f.phone = ?
        WHERE p.hidden = 0
        ORDER BY c.updated_at DESC, c.id DESC
    ]], { phone, phone, phone, phone }) or {}

    -- Enriquecimento simples para conversas diretas: define "displayName" com outro telefone
    for _, conv in ipairs(conversations) do
        if conv.type == "direct" and (not conv.name or conv.name == "") then
            local other = MySQL.query.await([[
                SELECT phone FROM whatsapp_participants WHERE conversation_id = ? AND phone <> ? LIMIT 1
            ]], { conv.id, phone })
            if other and other[1] then
                conv.name = other[1].phone
            end
        end
    end

    return { conversations = conversations }
end

--[[
    Retorna mensagens de uma conversa, validando participação.
]]
function API.getMessages(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { messages = {} } end

    local convId = tonumber(data and data.conversationId)
    if not convId then return { messages = {} } end

    local isMember = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND hidden = 0", { convId, phone })
    if not isMember then return { messages = {} } end

    local messages = MySQL.query.await([[
        SELECT id, sender_phone, content, created_at
        FROM whatsapp_messages
        WHERE conversation_id = ?
        ORDER BY created_at ASC, id ASC
        LIMIT 500
    ]], { convId }) or {}

    return { messages = messages }
end

--[[
    Marca mensagens como lidas numa conversa.
]]
function API.markMessagesAsRead(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    if not convId then return { success = false } end

    local isMember = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND hidden = 0", { convId, phone })
    if not isMember then return { success = false } end

    local unread = MySQL.query.await([[
        SELECT m.id FROM whatsapp_messages m
        LEFT JOIN whatsapp_reads r ON r.message_id = m.id AND r.phone = ?
        WHERE m.conversation_id = ? AND m.sender_phone <> ? AND r.message_id IS NULL
        LIMIT 1000
    ]], { phone, convId, phone }) or {}

    if #unread > 0 then
        for _, row in ipairs(unread) do
            MySQL.insert.await("INSERT IGNORE INTO whatsapp_reads (message_id, phone) VALUES (?, ?)", { row.id, phone })
        end
    end

    TriggerClientEvent("whatsapp:messagesRead", src, { conversationId = convId })
    return { success = true }
end

--[[
    Marca todas as mensagens como lidas em todas as conversas do usuário.
]]
function API.markAllAsRead()
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convs = MySQL.query.await("SELECT conversation_id FROM whatsapp_participants WHERE phone = ? AND hidden = 0", { phone }) or {}
    for _, c in ipairs(convs) do
        API.markMessagesAsRead({ conversationId = c.conversation_id })
    end
    return { success = true }
end

--[[
    Atualiza favorito de uma conversa para o usuário.
]]
function API.updateFavourite(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    local fav    = data and data.isFavourite and 1 or 0
    if not convId then return { success = false } end

    local isMember = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ?", { convId, phone })
    if not isMember then return { success = false } end

    MySQL.insert.await([[
        INSERT INTO whatsapp_favourites (conversation_id, phone, is_favourite)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE is_favourite = VALUES(is_favourite)
    ]], { convId, phone, fav })

    TriggerClientEvent("whatsapp:conversationUpdated", src, { conversationId = convId, is_favourite = fav })
    return { success = true }
end

--[[
    Anti-spam simples para envio de mensagens.
]]
local sendCooldown = {}

--[[
    Envia mensagem direta ou em grupo.
    data: { to (opcional em direct), conversationId (opcional), content }
]]
function API.sendMessage(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false, error = "Sem telefone" } end

    local now = os.time()
    local last = sendCooldown[src] or 0
    if now - last < 1 then
        return { success = false, error = "Aguarde um instante" }
    end
    sendCooldown[src] = now

    local content = sanitize(data and data.content or "", 2000)
    if content == "" then return { success = false, error = "Mensagem vazia" } end

    local convId = tonumber(data and data.conversationId)

    if not convId then
        local dest = data and data.to and tostring(data.to) or nil
        if not isValidPhone(dest) then
            return { success = false, error = "Destino inválido" }
        end
        convId = getOrCreateDirectConversation(phone, dest)
        if not convId then
            return { success = false, error = "Falha ao criar conversa" }
        end
    end

    local isMember = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND hidden = 0", { convId, phone })
    if not isMember then return { success = false, error = "Sem permissão" } end

    local msgId = MySQL.insert.await([[
        INSERT INTO whatsapp_messages (conversation_id, sender_phone, content) VALUES (?, ?, ?)
    ]], { convId, phone, content })

    MySQL.update.await("UPDATE whatsapp_conversations SET updated_at = CURRENT_TIMESTAMP WHERE id = ?", { convId })

    local participants = MySQL.query.await("SELECT phone FROM whatsapp_participants WHERE conversation_id = ? AND hidden = 0", { convId }) or {}
    local payload = { conversationId = convId, id = msgId, sender_phone = phone, content = content, created_at = os.date("!%Y-%m-%d %H:%M:%S") }

    for _, p in ipairs(participants) do
        local targetPhone = p.phone
        local targetSrc = phoneToSource[targetPhone]
        if targetSrc then
            TriggerClientEvent("whatsapp:newMessage", targetSrc, payload)
            TriggerClientEvent("whatsapp:conversationUpdated", targetSrc, { conversationId = convId })
        end
    end

    return { success = true, conversationId = convId, messageId = msgId }
end

--[[
    Remove/oculta uma conversa apenas para o usuário.
]]
function API.deleteConversation(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    if not convId then return { success = false } end

    local isMember = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ?", { convId, phone })
    if not isMember then return { success = false } end

    MySQL.update.await("UPDATE whatsapp_participants SET hidden = 1 WHERE conversation_id = ? AND phone = ?", { convId, phone })
    TriggerClientEvent("whatsapp:conversationUpdated", src, { conversationId = convId, hidden = 1 })
    return { success = true }
end

--[[
    Cria um grupo.
    data: { name, members = { "+55..." , ... } }
]]
function API.createGroup(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false, error = "Sem telefone" } end

    local name = sanitize(data and data.name or "", 80)
    if name == "" then return { success = false, error = "Nome inválido" } end

    local members = data and data.members or {}
    if type(members) ~= "table" then members = {} end

    local convId = MySQL.insert.await("INSERT INTO whatsapp_conversations (type, name, created_by) VALUES ('group', ?, ?)", { name, phone })
    if not convId then return { success = false, error = "Falha ao criar grupo" } end

    -- criador vira admin
    MySQL.insert.await("INSERT IGNORE INTO whatsapp_participants (conversation_id, phone, role) VALUES (?, ?, 'admin')", { convId, phone })

    for _, m in ipairs(members) do
        if isValidPhone(m) and tostring(m) ~= phone then
            MySQL.insert.await("INSERT IGNORE INTO whatsapp_participants (conversation_id, phone, role) VALUES (?, ?, 'member')", { convId, tostring(m) })
        end
    end

    -- notifica membros online
    local participants = MySQL.query.await("SELECT phone FROM whatsapp_participants WHERE conversation_id = ?", { convId }) or {}
    local payload = { conversationId = convId, name = name }
    for _, p in ipairs(participants) do
        local s = phoneToSource[p.phone]
        if s then
            TriggerClientEvent("whatsapp:groupCreated", s, payload)
            TriggerClientEvent("whatsapp:conversationUpdated", s, { conversationId = convId })
        end
    end

    return { success = true, conversationId = convId }
end

--[[
    Retorna informações do grupo: nome, membros, admins.
]]
function API.getGroupInfo(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false, error = "Sem telefone" } end

    local convId = tonumber(data and data.conversationId)
    if not convId then return { success = false, error = "Conversa inválida" } end

    local conv = MySQL.single and MySQL.single.await and MySQL.single.await("SELECT id, type, name FROM whatsapp_conversations WHERE id = ?", { convId })
                    or (MySQL.query.await("SELECT id, type, name FROM whatsapp_conversations WHERE id = ?", { convId }) or {})[1]
    if not conv or conv.type ~= "group" then
        return { success = false, error = "Não é um grupo" }
    end

    local isMember = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND hidden = 0", { convId, phone })
    if not isMember then return { success = false, error = "Sem permissão" } end

    local members = MySQL.query.await("SELECT phone, role FROM whatsapp_participants WHERE conversation_id = ?", { convId }) or {}
    return { success = true, name = conv.name, members = members }
end

--[[
    Sai do grupo.
]]
function API.leaveGroup(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    if not convId then return { success = false } end

    local convType = MySQL.scalar.await("SELECT type FROM whatsapp_conversations WHERE id = ?", { convId })
    if convType ~= "group" then return { success = false } end

    MySQL.execute.await("DELETE FROM whatsapp_participants WHERE conversation_id = ? AND phone = ?", { convId, phone })

    local remaining = MySQL.scalar.await("SELECT COUNT(*) FROM whatsapp_participants WHERE conversation_id = ?", { convId })
    if remaining == 0 then
        MySQL.execute.await("DELETE FROM whatsapp_conversations WHERE id = ?", { convId })
    end

    TriggerClientEvent("whatsapp:conversationUpdated", src, { conversationId = convId })
    return { success = true }
end

--[[
    Exclui o grupo (apenas admin).
]]
function API.deleteGroup(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    if not convId then return { success = false } end

    local isAdmin = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND role = 'admin'", { convId, phone })
    if not isAdmin then return { success = false } end

    MySQL.execute.await("DELETE FROM whatsapp_conversations WHERE id = ?", { convId })
    return { success = true }
end

--[[
    Adiciona membro ao grupo (apenas admin).
]]
function API.addMemberToGroup(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    local newMem = data and data.phone and tostring(data.phone) or nil
    if not convId or not isValidPhone(newMem) then return { success = false } end

    local isAdmin = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND role = 'admin'", { convId, phone })
    if not isAdmin then return { success = false } end

    MySQL.insert.await("INSERT IGNORE INTO whatsapp_participants (conversation_id, phone, role) VALUES (?, ?, 'member')", { convId, newMem })
    local s = phoneToSource[newMem]
    if s then
        TriggerClientEvent("whatsapp:conversationUpdated", s, { conversationId = convId })
    end
    return { success = true }
end

--[[
    Remove membro do grupo (apenas admin).
]]
function API.removeMemberFromGroup(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    local mem    = data and data.phone and tostring(data.phone) or nil
    if not convId or not isValidPhone(mem) then return { success = false } end

    local isAdmin = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND role = 'admin'", { convId, phone })
    if not isAdmin then return { success = false } end

    MySQL.execute.await("DELETE FROM whatsapp_participants WHERE conversation_id = ? AND phone = ?", { convId, mem })
    local s = phoneToSource[mem]
    if s then
        TriggerClientEvent("whatsapp:conversationUpdated", s, { conversationId = convId })
    end
    return { success = true }
end

--[[
    Atualiza nome do grupo (apenas admin).
]]
function API.updateGroupName(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    local name   = sanitize(data and data.name or "", 80)
    if not convId or name == "" then return { success = false } end

    local isAdmin = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND role = 'admin'", { convId, phone })
    if not isAdmin then return { success = false } end

    MySQL.update.await("UPDATE whatsapp_conversations SET name = ? WHERE id = ?", { name, convId })

    local members = MySQL.query.await("SELECT phone FROM whatsapp_participants WHERE conversation_id = ?", { convId }) or {}
    for _, p in ipairs(members) do
        local s = phoneToSource[p.phone]
        if s then
            TriggerClientEvent("whatsapp:conversationUpdated", s, { conversationId = convId, name = name })
        end
    end

    return { success = true }
end

--[[
    Promove membro a admin (apenas admin).
]]
function API.promoteToAdmin(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    local mem    = data and data.phone and tostring(data.phone) or nil
    if not convId or not isValidPhone(mem) then return { success = false } end

    local isAdmin = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND role = 'admin'", { convId, phone })
    if not isAdmin then return { success = false } end

    MySQL.update.await("UPDATE whatsapp_participants SET role = 'admin' WHERE conversation_id = ? AND phone = ?", { convId, mem })
    return { success = true }
end

--[[
    Remove permissão de admin (apenas admin).
]]
function API.removeAdmin(data)
    local src   = source
    local phone = getPlayerPhone(src)
    if not phone then return { success = false } end

    local convId = tonumber(data and data.conversationId)
    local mem    = data and data.phone and tostring(data.phone) or nil
    if not convId or not isValidPhone(mem) then return { success = false } end

    local isAdmin = MySQL.scalar.await("SELECT 1 FROM whatsapp_participants WHERE conversation_id = ? AND phone = ? AND role = 'admin'", { convId, phone })
    if not isAdmin then return { success = false } end

    MySQL.update.await("UPDATE whatsapp_participants SET role = 'member' WHERE conversation_id = ? AND phone = ?", { convId, mem })
    return { success = true }
end

--[[
    Sincroniza cache de telefone->source ao iniciar recurso para jogadores já conectados.
]]
CreateThread(function()
    Wait(2000)
    for _, src in ipairs(GetPlayers()) do
        local s = tonumber(src)
        if s then
            local phone = getPlayerPhone(s)
            if phone then
                phoneToSource[phone] = s
            end
        end
    end
end)
