local function isLanded(entity)
    return Entity(entity).state.aendirDrone == 'landed'
end

local function pickup(entity)
    local ok = lib.callback.await('aendir-drone:pickup', false, NetworkGetNetworkIdFromEntity(entity))
    Utils.Notify(ok and 'success' or 'error', ok and Config.Text.pickedUp or Config.Text.cannotPickup)
end

local function nearestDrone()
    local c = GetEntityCoords(cache.ped)
    local obj = GetClosestObjectOfType(c.x, c.y, c.z, Config.PickupDistance, Config.Model, false, false, false)
    if obj ~= 0 and isLanded(obj) then return obj end
    return nil
end

local function promptLoop(obj)
    lib.showTextUI(('[E] %s'):format(Config.Text.pickup))
    while DoesEntityExist(obj) and nearestDrone() == obj do
        if IsControlJustPressed(0, 38) then
            pickup(obj)
            break
        end
        Wait(0)
    end
    lib.hideTextUI()
end

local function startFallback()
    CreateThread(function()
        while true do
            local obj = not Flight.active and nearestDrone()
            if obj then promptLoop(obj) end
            Wait(500)
        end
    end)
end

local function startTarget()
    exports.ox_target:addModel(Config.Model, {
        {
            name = 'aendir_drone_pickup',
            icon = 'fa-solid fa-hand',
            label = Config.Text.pickup,
            distance = Config.PickupDistance,
            canInteract = function(entity) return isLanded(entity) end,
            onSelect = function(data) pickup(data.entity) end,
        },
    })
end

if Config.Target == 'ox_target' then
    startTarget()
else
    startFallback()
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() or Config.Target ~= 'ox_target' then return end
    exports.ox_target:removeModel(Config.Model, 'aendir_drone_pickup')
end)
