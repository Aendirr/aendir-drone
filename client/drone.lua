Drone = {}

local function waitNetworked(obj)
    local timeout = GetGameTimer() + 2000
    while not NetworkGetEntityIsNetworked(obj) and GetGameTimer() < timeout do
        NetworkRegisterEntityAsNetworked(obj)
        Wait(0)
    end
    return NetworkGetEntityIsNetworked(obj)
end

function Drone.Spawn()
    lib.requestModel(Config.Model)
    local pos = GetOffsetFromEntityInWorldCoords(cache.ped, 0.0, 1.2, 0.6)
    local obj = CreateObject(Config.Model, pos.x, pos.y, pos.z, true, true, false)
    SetModelAsNoLongerNeeded(Config.Model)
    if not waitNetworked(obj) then
        DeleteEntity(obj)
        return nil
    end
    SetEntityHeading(obj, GetEntityHeading(cache.ped))
    SetEntityDynamic(obj, true)
    SetEntityHasGravity(obj, false)
    ActivatePhysics(obj)
    return obj, NetworkGetNetworkIdFromEntity(obj)
end

local function settle(obj, netId)
    if not DoesEntityExist(obj) then return end
    SetEntityVelocity(obj, 0.0, 0.0, 0.0)
    FreezeEntityPosition(obj, true)
    TriggerServerEvent('aendir-drone:server:landed', netId)
end

function Drone.Land(obj, netId)
    local timeout = GetGameTimer() + 20000
    while DoesEntityExist(obj) and GetEntityHeightAboveGround(obj) > 0.3 and GetGameTimer() < timeout do
        SetEntityVelocity(obj, 0.0, 0.0, -Config.Flight.landingSpeed)
        Wait(0)
    end
    settle(obj, netId)
end

function Drone.Crash(obj, netId)
    SetEntityHasGravity(obj, true)
    ActivatePhysics(obj)
    Wait(500)
    local timeout = GetGameTimer() + 10000
    while DoesEntityExist(obj) and #GetEntityVelocity(obj) > 0.2 and GetGameTimer() < timeout do
        Wait(100)
    end
    settle(obj, netId)
end
