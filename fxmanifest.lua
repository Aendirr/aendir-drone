fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'aendir-drone'
author 'Aendir Development'
version '1.0.0'
description 'Controllable camera drone with night vision, thermal and Rockstar Editor recording'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'locales/*.lua',
    'shared/locale.lua',
}

client_scripts {
    'client/utils.lua',
    'client/recorder.lua',
    'client/hud.lua',
    'client/camera.lua',
    'client/pilot.lua',
    'client/drone.lua',
    'client/flight.lua',
    'client/pickup.lua',
}

server_scripts {
    'server/bridge.lua',
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/hud.css',
    'web/hud.js',
}

dependencies {
    'ox_lib',
}
