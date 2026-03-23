local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

src = {}
Tunnel.bindInterface(GetCurrentResourceName(), src)
vCLIENT = Tunnel.getInterface(GetCurrentResourceName())

local adsCache = {}
local validCategories = {
    mercado = true,
    recrutamento = true,
    servicos = true
}

local categoryAliases = {
    market = "mercado",
    jobs = "recrutamento",
    recruitment = "recrutamento",
    services = "servicos",
    service = "servicos"
}

local DEBUG = GetConvar("deepweb_debug", "false") == "true"
local lastPost = {}
local COOLDOWN = 10

local function log(level, ...)
    local msg = table.concat({ ... }, " ")
    if level == "error" then
        print(("^1[DEEPWEB]^0 %s"):format(msg))
    elseif level == "warn" then
        print(("^3[DEEPWEB]^0 %s"):format(msg))
    else
        if DEBUG then
            print(("^2[DEEPWEB]^0 %s"):format(msg))
        end
    end
end

local function hasResource(resource)
    local state = GetResourceState(resource)
    return state == "started" or state == "starting"
end

local useOxmysql = hasResource("oxmysql") and exports.oxmysql ~= nil
local useMysqlAsync = type(MySQL) == "table" and type(MySQL.Async) == "table"

local function sanitizeText(text, minLen, maxLen)
    if type(text) ~= "string" then
        return nil
    end
    text = text:gsub("%s+", " ")
    text = text:gsub("^%s+", "")
    text = text:gsub("%s+$", "")
    if minLen and #text < minLen then
        return nil
    end
    if maxLen and #text > maxLen then
        text = string.sub(text, 1, maxLen)
    end
    return text
end

local function normalizeCategory(category)
    if type(category) ~= "string" then
        return "mercado"
    end
    category = string.lower(category)
    if categoryAliases[category] then
        category = categoryAliases[category]
    end
    if not validCategories[category] then
        category = "mercado"
    end
    return category
end

local function getUserId(source)
    local user_id = vRP.getUserId(source)
    if not user_id then
        return nil
    end
    return user_id
end

local function dbFetchAll(query, params)
    if useOxmysql then
        return exports.oxmysql:fetchSync(query, params or {}) or {}
    elseif useMysqlAsync then
        local p = promise.new()
        MySQL.Async.fetchAll(query, params or {}, function(result)
            p:resolve(result or {})
        end)
        return Citizen.Await(p)
    else
        return {}
    end
end

local function dbExecute(query, params)
    if useOxmysql then
        return exports.oxmysql:executeSync(query, params or {}) or 0
    elseif useMysqlAsync then
        local p = promise.new()
        MySQL.Async.execute(query, params or {}, function(affected)
            p:resolve(affected or 0)
        end)
        return Citizen.Await(p)
    else
        return 0
    end
end

local function dbInsertAd(category, title, description, price, phone, user_id)
    if not (useOxmysql or useMysqlAsync) then
        return nil
    end
    local createdAt = os.time()
    local params = {
        ["@user_id"] = user_id,
        ["@category"] = category,
        ["@title"] = title,
        ["@description"] = description,
        ["@price"] = price,
        ["@contact_phone"] = phone,
        ["@created_at"] = createdAt
    }
    local query = "INSERT INTO lb_deepweb_ads (user_id, category, title, description, price, contact_phone, created_at, active) VALUES (@user_id, @category, @title, @description, @price, @contact_phone, @created_at, 1)"
    if useOxmysql then
        local id = exports.oxmysql:insertSync(query, params)
        return id, createdAt
    else
        dbExecute(query, params)
        return nil, createdAt
    end
end

local function buildAdRow(row)
    return {
        id = row.id,
        userId = row.user_id,
        category = row.category,
        title = row.title,
        description = row.description,
        price = row.price,
        phone = row.contact_phone,
        createdAt = row.created_at
    }
end

local function loadAdsFromDatabase(category)
    if not (useOxmysql or useMysqlAsync) then
        adsCache[category] = adsCache[category] or {}
        return adsCache[category]
    end
    local rows = dbFetchAll("SELECT id, user_id, category, title, description, price, contact_phone, created_at FROM lb_deepweb_ads WHERE category = @category AND active = 1 ORDER BY created_at DESC LIMIT 100", {
        ["@category"] = category
    })
    local list = {}
    for i = 1, #rows do
        list[#list + 1] = buildAdRow(rows[i])
    end
    adsCache[category] = list
    return list
end

local function addAdToCache(category, ad)
    adsCache[category] = adsCache[category] or {}
    table.insert(adsCache[category], 1, ad)
end

CreateThread(function()
    if useOxmysql or useMysqlAsync then
        local query = [[
            CREATE TABLE IF NOT EXISTS lb_deepweb_ads (
                id INT AUTO_INCREMENT PRIMARY KEY,
                user_id INT NOT NULL,
                category VARCHAR(32) NOT NULL,
                title VARCHAR(64) NOT NULL,
                description TEXT NOT NULL,
                price INT NOT NULL DEFAULT 0,
                contact_phone VARCHAR(32),
                created_at INT NOT NULL,
                active TINYINT(1) NOT NULL DEFAULT 1,
                INDEX idx_category_created (category, created_at),
                INDEX idx_user (user_id)
            )
        ]]
        dbExecute(query)
    end
end)

function src.getAds(category)
    local source = source
    local user_id = getUserId(source)
    if not user_id then
        return {
            success = false,
            message = "Usuário inválido",
            ads = {}
        }
    end
    category = normalizeCategory(category)
    local ads = loadAdsFromDatabase(category)
    return {
        success = true,
        ads = ads,
        category = category
    }
end

function src.addAd(data)
    local source = source
    local user_id = getUserId(source)
    if not user_id or type(data) ~= "table" then
        log("error", "addAd invalid user/data src", tostring(source))
        return {
            success = false,
            message = "Dados inválidos",
            ads = {}
        }
    end
    local now = os.time()
    if lastPost[user_id] and (now - lastPost[user_id]) < COOLDOWN then
        local wait = COOLDOWN - (now - lastPost[user_id])
        return { success = false, message = ("Aguarde %ds para publicar novamente."):format(wait), ads = loadAdsFromDatabase(normalizeCategory(data.category)) }
    end
    local category = normalizeCategory(data.category)
    local title = sanitizeText(data.title, 3, 64)
    local description = sanitizeText(data.description, 8, 512)
    local price = tonumber(data.price) or 0
    if price < 0 then
        price = 0
    end
    if not title or not description then
        log("warn", "addAd validation failed user", user_id)
        return { success = false, message = "Preencha título (≥3) e descrição (≥8).", ads = loadAdsFromDatabase(category) }
    end
    local image = nil
    if type(data.image) == "string" and data.image ~= "" then
        if #data.image > 300 then
            return { success = false, message = "URL da imagem muito longa.", ads = loadAdsFromDatabase(category) }
        end
        if not data.image:match("^https?://") then
            return { success = false, message = "URL da imagem inválida.", ads = loadAdsFromDatabase(category) }
        end
        image = data.image
    end
    local phone
    local okExport, srvPhone = pcall(function()
        if exports and exports["lb-phone"] and exports["lb-phone"].GetEquippedPhoneNumber then
            return exports["lb-phone"]:GetEquippedPhoneNumber(source)
        end
        return nil
    end)
    if okExport and type(srvPhone) == "string" and srvPhone ~= "" then
        phone = srvPhone
    else
        local okClient, result = pcall(function()
            return vCLIENT.getPhoneNumber(source)
        end)
        if okClient and type(result) == "string" and result ~= "" then
            phone = result
        end
    end
    if not (useOxmysql or useMysqlAsync) then
        log("warn", "addAd no database available; using memory only")
    end
    local id, createdAt = dbInsertAd(category, title, description, price, phone, user_id)
    if (useOxmysql or useMysqlAsync) and not id and not createdAt then
        log("error", "addAd database insert failed user", user_id)
        return { success = false, message = "Erro ao salvar anúncio no banco.", ads = loadAdsFromDatabase(category) }
    end
    local ad = {
        id = id,
        userId = user_id,
        category = category,
        title = title,
        description = description,
        price = price,
        phone = phone,
        createdAt = createdAt or os.time()
    }
    addAdToCache(category, ad)
    lastPost[user_id] = now
    TriggerClientEvent("deepweb:clearCache", -1)
    local ads = loadAdsFromDatabase(category)
    return { success = true, message = "Anúncio publicado com sucesso.", ads = ads, category = category }
end

function src.getAdvertiserPhone(targetUserId)
    local source = source
    local user_id = getUserId(source)
    if not user_id then
        return {
            success = false,
            message = "Usuário inválido"
        }
    end
    local uid = tonumber(targetUserId)
    if not uid then
        return {
            success = false,
            message = "Anúncio inválido"
        }
    end
    local phone
    if useOxmysql or useMysqlAsync then
        local rows = dbFetchAll("SELECT contact_phone FROM lb_deepweb_ads WHERE user_id = @user_id AND active = 1 ORDER BY created_at DESC LIMIT 1", {
            ["@user_id"] = uid
        })
        if rows[1] and rows[1].contact_phone and rows[1].contact_phone ~= "" then
            phone = rows[1].contact_phone
        end
    else
        for _, ads in pairs(adsCache) do
            for i = 1, #ads do
                local ad = ads[i]
                if ad.userId == uid and ad.phone and ad.phone ~= "" then
                    phone = ad.phone
                    break
                end
            end
            if phone then
                break
            end
        end
    end
    if not phone then
        return {
            success = false,
            message = "Telefone não encontrado"
        }
    end
    return {
        success = true,
        phone = phone,
        userId = uid
    }
end

