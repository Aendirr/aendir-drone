Utils = {}

function Utils.RotToDir(rot)
    local x, z = math.rad(rot.x), math.rad(rot.z)
    local c = math.abs(math.cos(x))
    return vec3(-math.sin(z) * c, math.cos(z) * c, math.sin(x))
end

function Utils.Clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

function Utils.ToVec(t)
    return vec3(t.x, t.y, t.z)
end

function Utils.Notify(kind, text)
    lib.notify({ type = kind, description = text })
end

local function pushButton(sf, index, control, label)
    BeginScaleformMovieMethod(sf, 'SET_DATA_SLOT')
    ScaleformMovieMethodAddParamInt(index)
    ScaleformMovieMethodAddParamPlayerNameString(GetControlInstructionalButton(0, control, true))
    BeginTextCommandScaleformString('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandScaleformString()
    EndScaleformMovieMethod()
end

function Utils.Buttons(list)
    local sf = RequestScaleformMovie('instructional_buttons')
    while not HasScaleformMovieLoaded(sf) do Wait(0) end
    BeginScaleformMovieMethod(sf, 'CLEAR_ALL')
    EndScaleformMovieMethod()
    for i, entry in ipairs(list) do
        pushButton(sf, i - 1, entry[1], entry[2])
    end
    BeginScaleformMovieMethod(sf, 'DRAW_INSTRUCTIONAL_BUTTONS')
    EndScaleformMovieMethod()
    return sf
end

function Utils.ReleaseButtons(sf)
    if sf then SetScaleformMovieAsNoLongerNeeded(sf) end
end
