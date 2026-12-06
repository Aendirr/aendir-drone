Hud = {}

local nextUpdate = 0

function Hud.Show(visible)
    SendNUIMessage({ action = 'hud', show = visible, text = Config.Text.ui, rtl = Config.Text.rtl == true })
end

local function warning(data)
    if data.signal <= 0.0 then return 'signalLost' end
    if data.battery <= Config.Flight.lowBattery then return 'lowBattery' end
    if data.signal <= 1.0 - Config.Flight.weakSignal then return 'weakSignal' end
    return nil
end

function Hud.Update(data)
    local now = GetGameTimer()
    if now < nextUpdate then return end
    nextUpdate = now + 100
    SendNUIMessage({
        action = 'update',
        battery = data.battery,
        signal = data.signal,
        altitude = data.altitude,
        distance = data.distance,
        speed = data.speed,
        heading = data.heading,
        zoom = data.zoom,
        mode = data.mode,
        warning = warning(data),
    })
end
