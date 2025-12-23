fx_version 'adamant'
game 'gta5'

author 'RX DEV'
description 'Sistema de Radar y Control Aéreo Militar (ATC)'
version '1.0.0'

lua54 'yes'

client_scripts {
   'client/**.lua'
}

server_scripts {
    'server/**.lua'
}

shared_scripts {
   'config.lua',
   'shared/**.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/**.css',
    'html/**.js',
    --'html/img/**.png',
    --'html/sounds/**.mp3'
}
