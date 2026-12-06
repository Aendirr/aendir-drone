local drones = {}
local pilots = {}

local function getEntity(netId)
    local entity = NetworkGetEntityFromNetworkId(tonumber(netId) or 0)
    if not entity or entity == 0 or not DoesEntityExist(entity) then return nil end
    return entity
end

local function setStatus(entity, status)
    Entity(entity).state:set('aendirDrone', status, true)
end

local function distanceTo(src, entity)
    return #(GetEntityCoords(entity) - GetEntityCoords(GetPlayerPed(src)))
end

local function notify(src, kind, text)
    TriggerClientEvent('ox_lib:notify', src, { type = kind, description = text })
end

lib.callback.register('aendir-drone:deploy', function(src, netId)
    netId = tonumber(netId)
    if pilots[src] then return false end
    local entity = getEntity(netId)
    if not entity or GetEntityModel(entity) ~= Config.Model then return false end
    if distanceTo(src, entity) > 5.0 then return false end
    if not Bridge.RemoveItem(src, Config.Item) then return false end
    drones[netId] = { owner = src }
    pilots[src] = netId
    setStatus(entity, 'flying')
    return true
end)

RegisterNetEvent('aendir-drone:server:landed', function(netId)
    local src = source
    netId = tonumber(netId)
    local drone = drones[netId]
    if not drone or drone.owner ~= src then return end
    pilots[src] = nil
    drone.owner = nil
    local entity = getEntity(netId)
    if not entity then
        drones[netId] = nil
        return
    end
    setStatus(entity, 'landed')
end)

lib.callback.register('aendir-drone:pickup', function(src, netId)
    netId = tonumber(netId)
    local entity = getEntity(netId)
    if not drones[netId] or not entity then return false end
    if Entity(entity).state.aendirDrone ~= 'landed' then return false end
    if distanceTo(src, entity) > Config.PickupDistance + 1.5 then return false end
    drones[netId] = nil
    DeleteEntity(entity)
    Bridge.AddItem(src, Config.Item)
    return true
end)

AddEventHandler('playerDropped', function()
    local netId = pilots[source]
    pilots[source] = nil
    if not netId then return end
    drones[netId] = nil
    local entity = getEntity(netId)
    if entity then DeleteEntity(entity) end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for netId in pairs(drones) do
        local entity = getEntity(netId)
        if entity then DeleteEntity(entity) end
    end
end)

Bridge.RegisterUsable(Config.Item, function(src)
    if pilots[src] then return notify(src, 'error', Config.Text.busy) end
    TriggerClientEvent('aendir-drone:client:deploy', src)
end)
