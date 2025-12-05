fx_version 'cerulean'
game 'gta5'

author 'Noah Admin Panel V2'
description 'Professionelles Admin Panel für FiveM Server (V2)'
version '2.0.0'

shared_script 'config.lua'

client_scripts {
    'client/keybinds.lua',
    'client/main.lua',
    'client/player.lua'
}

server_scripts {
    'server/main.lua',
    'server/money.lua',
    'server/logs.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}
