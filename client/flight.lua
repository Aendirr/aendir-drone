Flight = { active = false }

local session

local function axis(negative, positive)
    local value = 0.0
    if IsDisabledControlPressed(0, negative) then value = value - 1.0 end
    if IsDisabledControlPressed(0, positive) then value = value + 1.0 end
    return value
end

local function updateLook(s)
    local c, k = Config.Camera, Config.Controls
    local sensitivity = c.sensitivity * (s.fov / c.fov)
    s.yaw = (s.yaw - GetDisabledControlNormal(0, 1) * sensitivity) % 360
    s.pitch = Utils.Clamp(s.pitch - GetDisabledControlNormal(0, 2) * sensitivity, c.minPitch, c.maxPitch)
    if IsDisabledControlJustPressed(0, k.zoomIn) then s.fov = s.fov - c.zoomStep end
    if IsDisabledControlJustPressed(0, k.zoomOut) then s.fov = s.fov + c.zoomStep end
    s.fov = Utils.Clamp(s.fov, c.minFov, c.maxFov)
end

local function updateMovement(s, dt)
    local f, k = Config.Flight, Config.Controls
    s.boost = IsDisabledControlPressed(0, k.boost)
    local rad = math.rad(s.yaw)
    local forward, right = vec3(-math.sin(rad), math.cos(rad), 0.0), vec3(math.cos(rad), math.sin(rad), 0.0)
    local move = forward * axis(k.back, k.forward) + right * axis(k.left, k.right)
    if #move > 1.0 then move = move / #move end
    local vertical = axis(k.down, k.up) * f.verticalSpeed
    if vertical > 0.0 and GetEntityHeightAboveGround(s.obj) >= f.maxAltitude then vertical = 0.0 end
    local target = move * (s.boost and f.boostSpeed or f.speed) + vec3(0.0, 0.0, vertical)
    s.velocity = s.velocity + (target - s.velocity) * math.min(1.0, f.acceleration * dt)
    SetEntityVelocity(s.obj, s.velocity.x, s.velocity.y, s.velocity.z)
    SetEntityRotation(s.obj, 0.0, 0.0, s.yaw, 2, true)
end

local function telemetry(s)
    local distance = #(GetEntityCoords(s.obj) - GetEntityCoords(cache.ped))
    return {
        battery = math.max(0.0, s.battery / Config.Flight.battery),
        signal = math.max(0.0, 1.0 - distance / Config.Flight.maxRange),
        altitude = GetEntityHeightAboveGround(s.obj),
        distance = distance,
        speed = #s.velocity * 3.6,
        heading = s.yaw,
        zoom = Config.Camera.fov / s.fov,
        mode = Camera.Mode(),
    }
end

local function failure(s, data)
    if not DoesEntityExist(s.obj) then return 'signal' end
    if data.signal <= 0.0 then return 'signal' end
    if data.battery <= 0.0 then return 'battery' end
    if Pilot.Hurt(s.health) then return 'hurt' end
    return nil
end

local function finish(s, reason)
    Flight.active = false
    Recorder.Stop()
    Camera.Destroy()
    Hud.Show(false)
    Utils.ReleaseButtons(s.buttons)
    Pilot.Stop()
    local t = Config.Text
    local messages = { exit = t.landing, battery = t.batteryEmpty, signal = t.lostSignal, hurt = t.lostSignal }
    Utils.Notify(reason == 'exit' and 'inform' or 'error', messages[reason])
    if not DoesEntityExist(s.obj) then return end
    if reason == 'exit' then return Drone.Land(s.obj, s.netId) end
    Drone.Crash(s.obj, s.netId)
end

local function handleActions(s)
    local k = Config.Controls
    if IsDisabledControlJustPressed(0, k.vision) then Camera.CycleMode() end
    if Config.Recording.enabled and IsDisabledControlJustPressed(0, k.record) then Recorder.Toggle() end
    return IsDisabledControlJustPressed(0, k.exit)
end

local function frame(s, dt)
    DisableAllControlActions(0)
    EnableControlAction(0, 249, true)
    HideHudAndRadarThisFrame()
    DrawScaleformMovieFullscreen(s.buttons, 255, 255, 255, 255, 0)
    if not DoesEntityExist(s.obj) then return finish(s, 'signal') end
    updateLook(s)
    updateMovement(s, dt)
    Camera.Update(s.yaw, s.pitch, s.fov)
    s.battery = s.battery - dt * (s.boost and Config.Flight.boostDrain or 1.0)
    Recorder.Tick()
    local data = telemetry(s)
    Hud.Update(data)
    local reason = failure(s, data)
    if reason then return finish(s, reason) end
    if handleActions(s) then finish(s, 'exit') end
end

local function loop()
    local last = GetGameTimer()
    while Flight.active do
        local now = GetGameTimer()
        frame(session, (now - last) / 1000)
        last = now
        Wait(0)
    end
end

local function flightButtons()
    local k, t = Config.Controls, Config.Text
    local list = { { k.exit, t.exit }, { k.vision, t.vision } }
    if Config.Recording.enabled then list[#list + 1] = { k.record, t.record } end
    for _, entry in ipairs({ { k.zoomIn, t.zoom }, { k.boost, t.boost }, { k.up, t.altitude }, { k.forward, t.move } }) do
        list[#list + 1] = entry
    end
    return Utils.Buttons(list)
end

local function newSession(obj, netId)
    return {
        obj = obj,
        netId = netId,
        yaw = GetEntityHeading(obj),
        pitch = -10.0,
        fov = Config.Camera.fov,
        velocity = vec3(0.0, 0.0, 0.0),
        battery = Config.Flight.battery,
        health = GetEntityHealth(cache.ped),
        buttons = flightButtons(),
    }
end

function Flight.Start()
    if Flight.active or cache.vehicle or IsPedSwimming(cache.ped) or IsEntityDead(cache.ped) then
        return Utils.Notify('error', Config.Text.busy)
    end
    local obj, netId = Drone.Spawn()
    if not obj then return Utils.Notify('error', Config.Text.busy) end
    if not lib.callback.await('aendir-drone:deploy', false, netId) then
        DeleteEntity(obj)
        return Utils.Notify('error', Config.Text.noDrone)
    end
    Flight.active = true
    session = newSession(obj, netId)
    Pilot.Start()
    Camera.Create(obj)
    Hud.Show(true)
    Utils.Notify('success', Config.Text.deployed)
    CreateThread(loop)
end

RegisterNetEvent('aendir-drone:client:deploy', Flight.Start)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() or not Flight.active then return end
    Flight.active = false
    Camera.Destroy()
    Pilot.Stop()
    if DoesEntityExist(session.obj) then DeleteEntity(session.obj) end
end)
