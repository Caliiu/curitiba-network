fx_version "adamant"
game "gta5"
title "LB Phone - Porto Seguros | Veículos"
description "App da Porto Seguros para visualizar veículos seguros no LB Phone"
author "Porto Seguros Team"
version "1.0.0"
lua54 "yes"
shared_script {
    "@vrp/lib/utils.lua",
    "lib/lib.lua",
    "lib/config.lua"
}
client_script "client.lua"
server_script {
    "@oxmysql/lib/MySQL.lua",
    "server.lua"
}
files {
    "ui/*",
    "ui/**/*"
}
ui_page "ui/index.html"
-- ui_page "http://localhost:3000"
dependencies {
    'vrp',
    'lb-phone'
}

-- 🛡️ Dump realizado com o ColdGG Dumper!

-- 🔹 Discord ColdGG: https://discord.gg/coldgg
-- 🔹 Convite permanente: https://discord.gg/gCXdybN6UK
