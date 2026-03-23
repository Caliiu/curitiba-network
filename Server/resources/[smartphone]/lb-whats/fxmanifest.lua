
fx_version "cerulean"
game "gta5"

title "WhatsApp"
description "WhatsApp - Mensagens Instantâneas"
author "mTT"

shared_scripts {
    "@vrp/lib/Utils.lua",
    "@vrp/lib/Tunnel.lua",
    "@vrp/lib/Proxy.lua"
}
client_script "client/**.lua"

server_scripts {
    "@vrp/config/Vehicle.lua",
    "@oxmysql/lib/MySQL.lua",
    "server/**.lua"
}

files {
    "ui/dist/**/*"
}

ui_page "ui/dist/index.html"
