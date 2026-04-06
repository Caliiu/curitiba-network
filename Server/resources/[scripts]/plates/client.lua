
local PLATE_URL    = "https://r2.fivemanage.com/m8xDmfxMY5L43JRXiJ7MA/plate02.png"
local PLATE_WIDTH  = 256
local PLATE_HEIGHT = 128


local plateTextures = {
    "plate01",
    "plate01b",
    "plate02",
    "plate02b",
    "plate03",
    "plate03b",
    "plate04",
    "plate04b",
    "plate05",
    "plate05b",
}

local applied = false

local function ApplyDUIPlates()
    if applied then return end

    for i, texName in ipairs(plateTextures) do
        local txdName = "mercosul_txd_" .. i
        local txd     = CreateRuntimeTxd(txdName)
        local dui     = CreateDui(PLATE_URL, PLATE_WIDTH, PLATE_HEIGHT)
        local handle  = GetDuiHandle(dui)
        local _tx     = CreateRuntimeTextureFromDuiHandle(txd, "mercosul_tex_" .. i, handle)

        AddReplaceTexture("vehshare", texName, txdName, "mercosul_tex_" .. i)
    end

    applied = true
end

local function RemovePlates()
    for _, texName in ipairs(plateTextures) do
        RemoveReplaceTexture("vehshare", texName)
    end
    applied = false
end

CreateThread(function()
    while not NetworkIsSessionStarted() do
        Wait(500)
    end
    ApplyDUIPlates()
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        RemovePlates()
    end
end)
