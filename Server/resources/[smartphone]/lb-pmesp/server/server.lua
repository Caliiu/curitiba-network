local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local vRPclient = Tunnel.getInterface("vRP")
local resourceName = GetCurrentResourceName()

local API = {}
Tunnel.bindInterface(resourceName, API)

local POLICE_PERMISSIONS = {
    "Admin",
    "admin.permissao",
    "administrador.permissao",
    "policia.permissao",
    "pm.permissao",
    "lb.phone.pmesp"
}

local ADMIN_GROUPS = {
    "Admin",
    "Administrador",
    "admin",
    "administrador"
}

local function getUserId(source)
    if not source then return nil end
    local uid = vRP.getUserId(source)
    if uid == nil then return nil end
    local n = tonumber(uid)
    return n or uid
end

local function hasAnyPermission(user_id, perms)
    if not user_id then return false end
    local uidNum = tonumber(user_id) or user_id
    for _,perm in ipairs(perms) do
        local ok, res = pcall(function()
            return vRP.hasPermission(uidNum, perm)
        end)
        if ok and res then
            return true
        end
    end
    return false
end

local function hasAnyGroup(user_id, groups)
    if not user_id then return false end
    local uidNum = tonumber(user_id) or user_id
    for _,grp in ipairs(groups) do
        local ok, res = pcall(function()
            return vRP.hasGroup(uidNum, grp)
        end)
        if ok and res then
            return true
        end
    end
    return false
end

local function groupsContainAdminish(user_id)
    local ok, groups = pcall(function()
        return vRP.getUserGroups(user_id)
    end)
    if ok and groups then
        for name,_ in pairs(groups) do
            local ln = tostring(name):lower()
            if ln:find("admin", 1, true) or ln:find("polic", 1, true) or ln == "pm" or ln:find("policia", 1, true) then
                return true
            end
        end
    end
    return false
end

local function isAuthorized(source)
    local uid = getUserId(source)
    if not uid then return false end
    if hasAnyPermission(uid, POLICE_PERMISSIONS) then
        return true
    end
    if hasAnyGroup(uid, ADMIN_GROUPS) then
        return true
    end
    if groupsContainAdminish(uid) then
        return true
    end
    local ok, rows = pcall(function()
        return MySQL.query.await("SELECT user_id FROM pmesp_users WHERE user_id = ? LIMIT 1", { uid })
    end)
    if ok and rows and rows[1] then
        return true
    end
    return false
end

local function getIdentityByUserId(user_id)
    local ok, rows = pcall(function()
        return MySQL.query.await("SELECT user_id, registration, name, firstname, age, phone FROM vrp_user_identities WHERE user_id = ?", { user_id })
    end)
    if ok and rows and rows[1] then
        return rows[1]
    end
    return nil
end

local function getUserNameInternal(user_id)
    local identity = getIdentityByUserId(user_id)
    if identity then
        local n = tostring(identity.name or "")
        local f = tostring(identity.firstname or "")
        local full = (n ~= "" and f ~= "") and (n .. " " .. f) or (n ~= "" and n or f)
        if full and full ~= "" then
            return full
        end
    end
    local ok2, name = pcall(function()
        return vRP.getUserName(user_id)
    end)
    if ok2 and name and name ~= "" then
        return name
    end
    return ("ID %s"):format(tostring(user_id))
end

function API.validateAccess()
    local src = source
    local success = isAuthorized(src)
    if not success then
        return { success = false, error = "Acesso negado: você não possui permissão para o app PMESP" }
    end
    local uid = getUserId(src)
    local name = uid and getUserNameInternal(uid) or nil
    return { success = true, name = name }
end

function API.getUserName()
    local src = source
    if not isAuthorized(src) then
        return nil
    end
    local uid = getUserId(src)
    if not uid then return nil end
    return getUserNameInternal(uid)
end

local function ensureProfileTable()
    pcall(function()
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS pmesp_users (
            user_id INT PRIMARY KEY,
            username VARCHAR(50) UNIQUE,
            password_hash CHAR(64),
            role ENUM('admin','officer') DEFAULT 'officer',
            created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
            last_login TIMESTAMP NULL DEFAULT NULL
        )]])
        local columns = MySQL.query.await("SHOW COLUMNS FROM pmesp_users")
        local have = {}
        for _,c in ipairs(columns or {}) do
            have[c.Field] = true
        end
        if not have.username then
            pcall(function() MySQL.query.await("ALTER TABLE pmesp_users ADD COLUMN username VARCHAR(50) UNIQUE") end)
        end
        if not have.password_hash then
            pcall(function() MySQL.query.await("ALTER TABLE pmesp_users ADD COLUMN password_hash CHAR(64)") end)
        end
        if not have.role then
            pcall(function() MySQL.query.await("ALTER TABLE pmesp_users ADD COLUMN role ENUM('admin','officer') DEFAULT 'officer'") end)
        end
        if not have.created_at then
            pcall(function() MySQL.query.await("ALTER TABLE pmesp_users ADD COLUMN created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP") end)
        end
        if not have.last_login then
            pcall(function() MySQL.query.await("ALTER TABLE pmesp_users ADD COLUMN last_login TIMESTAMP NULL DEFAULT NULL") end)
        end
    end)
end

local function sanitizeString(val, maxLen)
    if not val then return nil end
    if type(val) ~= "string" then
        val = tostring(val)
    end
    val = val:gsub("[^%w%s%-_%.]", "")
    val = val:gsub("^%s+", ""):gsub("%s+$", "")
    if maxLen and #val > maxLen then
        val = val:sub(1, maxLen)
    end
    return val
end

local function normalizeRole(role)
    role = sanitizeString(role or "", 16)
    if role == "admin" then return "admin" end
    return "officer"
end

local function getProfileByUsername(username)
    local ok, rows = pcall(function()
        return MySQL.query.await("SELECT user_id, username, role FROM pmesp_users WHERE username = ? LIMIT 1", { username })
    end)
    if ok and rows and rows[1] then return rows[1] end
    return nil
end

local function getProfileByUserId(user_id)
    local ok, rows = pcall(function()
        return MySQL.query.await("SELECT user_id, username, role FROM pmesp_users WHERE user_id = ? LIMIT 1", { user_id })
    end)
    if ok and rows and rows[1] then return rows[1] end
    return nil
end

function API.createProfile(data)
    local src = source
    local uid = getUserId(src)
    if not uid then return { success = false, error = "Usuário inválido" } end
    ensureProfileTable()
    local username = sanitizeString(data and data.username or "", 50)
    local password = tostring(data and data.password or "")
    local role = normalizeRole(data and data.role or "officer")
    if not username or username == "" or password == "" then
        return { success = false, error = "Usuário e senha são obrigatórios" }
    end
    local existingByName = getProfileByUsername(username)
    if existingByName and existingByName.user_id ~= uid then
        return { success = false, error = "Usuário já utilizado por outro ID" }
    end
    local ok = pcall(function()
        MySQL.query.await("INSERT INTO pmesp_users (user_id, username, password_hash, role) VALUES (?, ?, SHA2(?,256), ?) ON DUPLICATE KEY UPDATE username = VALUES(username), password_hash = SHA2(VALUES(password_hash),256), role = VALUES(role)", { uid, username, password, role })
    end)
    if not ok then
        return { success = false, error = "Erro ao salvar perfil" }
    end
    return { success = true }
end

function API.createAdminProfile(data)
    local src = source
    local uid = getUserId(src)
    if not uid then return { success = false, error = "Usuário inválido" } end
    if not (hasAnyPermission(uid, POLICE_PERMISSIONS) or hasAnyGroup(uid, ADMIN_GROUPS)) then
        return { success = false, error = "Sem permissão para criar admin" }
    end
    ensureProfileTable()
    local username = sanitizeString(data and data.username or "", 50)
    local password = tostring(data and data.password or "")
    if not username or username == "" or password == "" then
        return { success = false, error = "Usuário e senha são obrigatórios" }
    end
    local existingByName = getProfileByUsername(username)
    if existingByName and existingByName.user_id ~= uid then
        return { success = false, error = "Usuário já utilizado por outro ID" }
    end
    local ok = pcall(function()
        MySQL.query.await("INSERT INTO pmesp_users (user_id, username, password_hash, role) VALUES (?, ?, SHA2(?,256), 'admin') ON DUPLICATE KEY UPDATE username = VALUES(username), password_hash = SHA2(VALUES(password_hash),256), role = 'admin'", { uid, username, password })
    end)
    if not ok then
        return { success = false, error = "Erro ao salvar perfil admin" }
    end
    return { success = true }
end

function API.login(data)
    local src = source
    local uid = getUserId(src)
    if not uid then return { success = false, error = "Usuário inválido" } end
    ensureProfileTable()
    local username = sanitizeString(data and data.username or "", 50)
    local password = tostring(data and data.password or "")
    if not username or username == "" or password == "" then
        return { success = false, error = "Usuário e senha são obrigatórios" }
    end
    local ok, rows = pcall(function()
        return MySQL.query.await("SELECT user_id, role FROM pmesp_users WHERE username = ? AND password_hash = SHA2(?,256) LIMIT 1", { username, password })
    end)
    if ok and rows and rows[1] and tonumber(rows[1].user_id) == tonumber(uid) then
        pcall(function()
            MySQL.query.await("UPDATE pmesp_users SET last_login = CURRENT_TIMESTAMP WHERE user_id = ?", { uid })
        end)
        return { success = true, role = rows[1].role }
    end
    return { success = false, error = "Credenciais inválidas" }
end

local function sanitizeString(val, maxLen)
    if not val then return nil end
    if type(val) ~= "string" then
        val = tostring(val)
    end
    val = val:gsub("[^%w%s%-_]", "")
    if maxLen and #val > maxLen then
        val = val:sub(1, maxLen)
    end
    return val
end

local function findIdentityByRegistration(registration)
    local ok, rows = pcall(function()
        return MySQL.query.await("SELECT user_id, registration, name, firstname, age, phone FROM vrp_user_identities WHERE registration = ?", { registration })
    end)
    if ok and rows and rows[1] then
        return rows[1]
    end
    return nil
end

function API.searchRG(suspectID)
    local src = source
    if not isAuthorized(src) then
        return {}
    end
    local reg = sanitizeString(suspectID, 32)
    if not reg or reg == "" then
        return {}
    end
    local identity = findIdentityByRegistration(reg)
    if not identity then
        return {}
    end
    local response = {
        user_id = identity.user_id,
        registration = identity.registration,
        name = identity.name,
        firstname = identity.firstname,
        age = identity.age,
        phone = identity.phone
    }
    return response
end

local function firstRowOrNil(rows)
    if rows and rows[1] then return rows[1] end
    return nil
end

local function findVehicleByPlate(plate)
    local queries = {
        { sql = "SELECT user_id, vehicle, plate FROM vrp_user_vehicles WHERE plate = ?", map = function(r) return { user_id = r.user_id, model = r.vehicle, plate = r.plate } end },
        { sql = "SELECT user_id, vehicle, plate FROM vrp_vehicles WHERE plate = ?", map = function(r) return { user_id = r.user_id, model = r.vehicle, plate = r.plate } end },
        { sql = "SELECT owner as user_id, vehicle as model, plate FROM owned_vehicles WHERE plate = ?", map = function(r) return { user_id = r.user_id, model = r.model, plate = r.plate } end },
        { sql = "SELECT citizenid as user_id, model, plate FROM player_vehicles WHERE plate = ?", map = function(r) return { user_id = r.user_id, model = r.model, plate = r.plate } end }
    }
    for _,q in ipairs(queries) do
        local ok, rows = pcall(function()
            return MySQL.query.await(q.sql, { plate })
        end)
        if ok and rows and rows[1] then
            local mapped = q.map(rows[1])
            return mapped
        end
    end
    return nil
end

function API.searchVehicle(plate)
    local src = source
    if not isAuthorized(src) then
        return {}
    end
    local p = sanitizeString(plate, 16)
    if not p or p == "" then
        return {}
    end
    local vehicle = findVehicleByPlate(p)
    if not vehicle then
        return {}
    end
    local ownerName = nil
    if vehicle.user_id then
        ownerName = getUserNameInternal(vehicle.user_id)
    end
    return {
        plate = vehicle.plate or p,
        model = vehicle.model or nil,
        owner = ownerName or nil,
        owner_id = vehicle.user_id or nil
    }
end

local function getDriverLicenseInfoByUserId(user_id)
    local candidates = {
        {
            sql = "SELECT points, suspended, category FROM vrp_user_licenses WHERE user_id = ? AND license IN ('driver','driverlicense','cnh')",
            map = function(r) return { points = r.points or 0, suspended = r.suspended == 1 or r.suspended == true, category = r.category or "B" } end
        },
        {
            sql = "SELECT points, suspended, category FROM user_licenses WHERE owner = ? AND type IN ('driver','driverlicense','cnh')",
            map = function(r) return { points = r.points or 0, suspended = r.suspended == 1 or r.suspended == true, category = r.category or "B" } end
        }
    }
    for _,q in ipairs(candidates) do
        local ok, rows = pcall(function()
            return MySQL.query.await(q.sql, { user_id })
        end)
        if ok and rows and rows[1] then
            return q.map(rows[1])
        end
    end
    return nil
end

function API.searchCNH(suspectID)
    local src = source
    if not isAuthorized(src) then
        return false
    end
    local reg = sanitizeString(suspectID, 32)
    if not reg or reg == "" then
        return false
    end
    local identity = findIdentityByRegistration(reg)
    if not identity or not identity.user_id then
        return false
    end
    local info = getDriverLicenseInfoByUserId(identity.user_id)
    if not info then
        return false
    end
    return {
        holder = (identity.name or "") .. (identity.firstname and (" " .. identity.firstname) or ""),
        category = info.category or "B",
        points = info.points or 0,
        suspended = info.suspended and true or false
    }
end

local function getStolenVehiclesInternal()
    local candidates = {
        { sql = "SELECT plate, model, user_id, created_at FROM pmesp_stolen_vehicles", map = function(r) return { plate = r.plate, model = r.model, user_id = r.user_id, date = r.created_at } end },
        { sql = "SELECT plate, model, user_id, created_at FROM vrp_stolen_vehicles", map = function(r) return { plate = r.plate, model = r.model, user_id = r.user_id, date = r.created_at } end },
        { sql = "SELECT plate, model, owner as user_id, created_at FROM stolen_vehicles", map = function(r) return { plate = r.plate, model = r.model, user_id = r.user_id, date = r.created_at } end }
    }
    for _,q in ipairs(candidates) do
        local ok, rows = pcall(function()
            return MySQL.query.await(q.sql, {})
        end)
        if ok and rows and rows[1] then
            local list = {}
            for _,row in ipairs(rows) do
                table.insert(list, q.map(row))
            end
            return list
        end
    end
    return {}
end

function API.getStolenVehicles()
    local src = source
    if not isAuthorized(src) then
        return {}
    end
    local list = getStolenVehiclesInternal()
    for _,v in ipairs(list) do
        if v.user_id then
            v.owner = getUserNameInternal(v.user_id)
        end
    end
    return list
end

