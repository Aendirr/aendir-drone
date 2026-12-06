Bridge = {}

local usable = {}
local QBCore, ESX

if Config.Framework == 'qb' then
    QBCore = exports['qb-core']:GetCoreObject()
elseif Config.Framework == 'esx' then
    ESX = exports.es_extended:getSharedObject()
end

local inventories = {
    ox = {
        remove = function(src, item) return exports.ox_inventory:RemoveItem(src, item, 1) end,
        add = function(src, item) return exports.ox_inventory:AddItem(src, item, 1) end,
    },
    qb = {
        remove = function(src, item) return exports['qb-inventory']:RemoveItem(src, item, 1, false, 'aendir-drone') end,
        add = function(src, item) return exports['qb-inventory']:AddItem(src, item, 1, false, false, 'aendir-drone') end,
    },
    qs = {
        remove = function(src, item) return exports['qs-inventory']:RemoveItem(src, item, 1) end,
        add = function(src, item) return exports['qs-inventory']:AddItem(src, item, 1) end,
    },
}

local inventory = inventories[Config.Inventory]

function Bridge.RemoveItem(src, item)
    return inventory.remove(src, item) and true or false
end

function Bridge.AddItem(src, item)
    return inventory.add(src, item)
end

function Bridge.RegisterUsable(item, cb)
    local handler = function(src) cb(src) end
    if Config.Inventory == 'ox' then
        usable[item] = cb
    elseif Config.Inventory == 'qs' then
        exports['qs-inventory']:CreateUsableItem(item, handler)
    elseif Config.Framework == 'esx' then
        ESX.RegisterUsableItem(item, handler)
    elseif Config.Framework == 'qbx' then
        exports.qbx_core:CreateUseableItem(item, handler)
    else
        QBCore.Functions.CreateUseableItem(item, handler)
    end
end

exports('useItem', function(event, item, inv)
    if event ~= 'usingItem' then return end
    local cb = usable[item.name]
    if cb then cb(inv.id) end
end)
