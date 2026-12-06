Pilot = {}

local prop

local function attachProp()
    local cfg = Config.Pilot
    if not cfg.prop then return end
    lib.requestModel(cfg.prop)
    local c = GetEntityCoords(cache.ped)
    prop = CreateObject(cfg.prop, c.x, c.y, c.z, true, true, false)
    AttachEntityToEntity(
        prop, cache.ped, GetPedBoneIndex(cache.ped, cfg.bone),
        cfg.offset.x, cfg.offset.y, cfg.offset.z,
        cfg.rotation.x, cfg.rotation.y, cfg.rotation.z,
        true, true, false, true, 1, true
    )
    SetModelAsNoLongerNeeded(cfg.prop)
end

function Pilot.Start()
    local cfg = Config.Pilot
    lib.requestAnimDict(cfg.dict)
    TaskPlayAnim(cache.ped, cfg.dict, cfg.clip, 3.0, 3.0, -1, 49, 0, false, false, false)
    RemoveAnimDict(cfg.dict)
    attachProp()
end

function Pilot.Stop()
    StopAnimTask(cache.ped, Config.Pilot.dict, Config.Pilot.clip, 1.0)
    if prop and DoesEntityExist(prop) then DeleteEntity(prop) end
    prop = nil
end

function Pilot.Hurt(startHealth)
    return IsEntityDead(cache.ped) or GetEntityHealth(cache.ped) < startHealth or IsPedRagdoll(cache.ped)
end
