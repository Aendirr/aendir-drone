Recorder = { active = false }

local startedAt = 0

local function setState(active)
    Recorder.active = active
    SendNUIMessage({ action = 'recording', active = active })
end

local function start()
    if Recorder.active or not Config.Recording.enabled then return end
    StartRecording(1)
    Wait(300)
    if not IsRecording() then
        return Utils.Notify('error', Config.Text.recordFailed)
    end
    startedAt = GetGameTimer()
    setState(true)
    Utils.Notify('inform', Config.Text.recordStarted)
end

function Recorder.Stop()
    if not Recorder.active then return end
    if IsRecording() then StopRecordingAndSaveClip() end
    setState(false)
    Utils.Notify('success', Config.Text.recordSaved)
end

function Recorder.Toggle()
    if Recorder.active then return Recorder.Stop() end
    CreateThread(start)
end

function Recorder.Tick()
    if not Recorder.active then return end
    if not IsRecording() then return setState(false) end
    if GetGameTimer() - startedAt >= Config.Recording.maxDuration * 1000 then
        Recorder.Stop()
    end
end
