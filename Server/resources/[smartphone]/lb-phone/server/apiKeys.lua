-- Webhook para posts do instapic, recomendado ser um canal público
INSTAPIC_WEBHOOK = "https://discord.com/api/webhooks/1473700752479228006/Ye6ESFirX-Usa7nGmlBcI7VKAOyjKCoAisVqSK6uZ1_14wHGp4yypIFC1V_VCEUNNPjj"
-- Webhook para posts do birdy, recomendado ser um canal público
BIRDY_WEBHOOK = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl"

-- Webhook do Discord ou chave de API para logs do servidor
-- Recomendamos https://fivemanage.com/ para logs. Use o código "LBLOGS" para 20% de desconto no plano Logs Pro
LOGS = {
    Default = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl", -- defina como false para desabilitar
    Calls = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Messages = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    InstaPic = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Birdy = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    YellowPages = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Marketplace = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Mail = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Wallet = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    DarkChat = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Services = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Crypto = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Trendy = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl",
    Uploads = "https://discord.com/api/webhooks/1461769238074364180/EzwZ8UJE0pM7XcQbP_sBRIqGB_V1YvZqP6XkZZw3V0Msx39EKUuXs8XyyG4wmYASsiLl" -- todos os uploads da câmera irão para aqui
}

DISCORD_TOKEN = nil -- você pode definir um token de bot do discord aqui para obter o avatar do discord dos jogadores para logs

-- Defina suas chaves de API para upload de mídia aqui.
-- Por favor, note que a chave de API precisa corresponder ao método de upload correto definido em Config.UploadMethod.
-- O método de upload padrão é Fivemanage
-- Você pode obter suas chaves de API em https://fivemanage.com/
-- Use o código LBPHONE10 para 10% de desconto no Fivemanage
-- Um tutorial em vídeo de como configurar o Fivemanage pode ser encontrado aqui: https://www.youtube.com/watch?v=y3bCaHS6Moc
API_KEYS = {
    Video = "BPulpxqWITYSWLuV1ckYxclmaUtcJiOL",
    Image = "35rCOiBw3sNXcqO1G19C1Iemu2PszebK",
    Audio = "YKcNx2cQwDEkViD3gU4hIIsVOhGHETcG",
}

-- Aqui você pode definir suas credenciais para Config.DynamicWebRTC
-- Isso é necessário se chamadas de vídeo ou transmissões ao vivo do InstaPic não estiverem funcionando
-- Você pode obter suas credenciais em https://dash.cloudflare.com/?to=/:account/realtime/turn/overview
WEBRTC = {
    TokenID = nil,
    APIToken = nil,
}
