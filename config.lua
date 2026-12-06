Config = {}
Locales = {}

Config.Locale = 'en'

Config.Framework = 'qbx'
Config.Inventory = 'ox'
Config.Target = 'ox_target'

Config.Item = 'drone'
Config.Model = `ch_prop_casino_drone_02a`
Config.PickupDistance = 2.0

Config.Flight = {
    speed = 8.0,
    boostSpeed = 18.0,
    verticalSpeed = 4.0,
    acceleration = 4.0,
    landingSpeed = 2.5,
    maxRange = 300.0,
    weakSignal = 0.8,
    maxAltitude = 120.0,
    battery = 300,
    boostDrain = 2.0,
    lowBattery = 0.2,
}

Config.Camera = {
    offsetZ = -0.15,
    fov = 60.0,
    minFov = 10.0,
    maxFov = 90.0,
    zoomStep = 5.0,
    sensitivity = 8.0,
    minPitch = -89.0,
    maxPitch = 30.0,
    nightVision = true,
    thermal = true,
}

Config.Pilot = {
    dict = 'amb@world_human_seat_wall_tablet@female@base',
    clip = 'base',
    prop = `prop_cs_tablet`,
    bone = 60309,
    offset = vec3(0.03, 0.002, -0.0),
    rotation = vec3(10.0, 160.0, 0.0),
}

Config.Recording = {
    enabled = true,
    maxDuration = 300,
}

Config.Controls = {
    forward = 32,
    back = 33,
    left = 34,
    right = 35,
    up = 22,
    down = 36,
    boost = 21,
    zoomIn = 15,
    zoomOut = 14,
    vision = 38,
    record = 45,
    exit = 177,
}
