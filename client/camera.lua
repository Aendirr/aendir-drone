Camera = {}

local cam
local modes = { 'normal' }
local modeIndex = 1

if Config.Camera.nightVision then modes[#modes + 1] = 'night' end
if Config.Camera.thermal then modes[#modes + 1] = 'thermal' end

local function applyMode()
    local mode = modes[modeIndex]
    SetNightvision(mode == 'night')
    SetSeethrough(mode == 'thermal')
end

function Camera.Create(obj)
    cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    AttachCamToEntity(cam, obj, 0.0, 0.0, Config.Camera.offsetZ, true)
    SetCamFov(cam, Config.Camera.fov)
    RenderScriptCams(true, true, 500, true, true)
    SetFocusEntity(obj)
    modeIndex = 1
    applyMode()
end

function Camera.Update(yaw, pitch, fov)
    if not cam then return end
    SetCamRot(cam, pitch, 0.0, yaw, 2)
    SetCamFov(cam, fov)
end

function Camera.CycleMode()
    modeIndex = modeIndex % #modes + 1
    applyMode()
    PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', false)
end

function Camera.Mode()
    return modes[modeIndex]
end

function Camera.Destroy()
    modeIndex = 1
    applyMode()
    RenderScriptCams(false, true, 500, true, true)
    if cam then DestroyCam(cam, false) end
    cam = nil
    ClearFocus()
end
