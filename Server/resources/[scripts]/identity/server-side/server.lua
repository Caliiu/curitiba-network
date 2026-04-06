local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

Seven = {}
Tunnel.bindInterface(GetCurrentResourceName(),Seven)

function Seven.PlayerIdentity()
    local source = source
    local Passport = vRP.Passport(source)
    local identity = vRP.Identity(Passport)
    
    return {
        name = vRP.FullName(Passport),
        passport = Passport,
        phone = "777-777",
        wallet = vRP.GetBank(Passport),
        coins = vRP.UserGemstone(identity.License),
        job = vRP.GetUserType(Passport),
        maritalStatus = "Solteiro",
        blood = Sanguine(identity.Blood),
    }
end
