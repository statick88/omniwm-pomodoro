-- Add this controller to ~/.config/omniwm/init.luau.
-- OmniWM configuration owns automatic Pomodoro effects because configuration
-- timers may directly use launch, notify, and durable store APIs. The widget
-- invokes only the explicitly authorized skip command below.

local STORE_KEY = "pomodoro.v1"
local DURATIONS = { work = 25 * 60, shortBreak = 5 * 60, longBreak = 15 * 60 }
local URGENCY_START = 5 * 60
local FINAL_MINUTE = 60

local function defaultTimer()
    return {
        phase = "work",
        running = false,
        endsAt = 0,
        pausedRemaining = DURATIONS.work,
        sessions = 0,
        lastUrgencySecond = nil,
    }
end

local function normalize(timer)
    if type(timer) ~= "table" then
        return defaultTimer()
    end

    local phase = timer.phase
    if phase ~= "work" and phase ~= "shortBreak" and phase ~= "longBreak" then
        phase = "work"
    end

    return {
        phase = phase,
        running = timer.running == true,
        endsAt = tonumber(timer.endsAt) or 0,
        pausedRemaining = math.max(0, tonumber(timer.pausedRemaining) or DURATIONS[phase]),
        sessions = math.max(0, math.floor(tonumber(timer.sessions) or 0)),
        lastUrgencySecond = tonumber(timer.lastUrgencySecond),
    }
end

local function load()
    return normalize(omniwm.store.get(STORE_KEY))
end

local function save(timer)
    local ok, err = omniwm.store.set(STORE_KEY, timer)
    if not ok then
        omniwm.log("Pomodoro: unable to save timer state: " .. tostring(err))
    end
end

local function remaining(timer, now)
    if timer.running then
        return math.max(0, math.ceil(timer.endsAt - now))
    end
    return timer.pausedRemaining
end

local function nextPhase(timer)
    if timer.phase == "work" then
        timer.sessions = timer.sessions + 1
        timer.phase = timer.sessions % 4 == 0 and "longBreak" or "shortBreak"
        omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Glass.aiff" })
        omniwm.notify("Focus session complete — time for a break.")
    else
        timer.phase = "work"
        omniwm.notify("Break complete — ready for the next focus session.")
    end

    timer.running = false
    timer.endsAt = 0
    timer.pausedRemaining = DURATIONS[timer.phase]
    timer.lastUrgencySecond = nil
    save(timer)
end

local function startPhase(phase)
    local timer = load()
    timer.phase = phase
    timer.running = true
    timer.endsAt = os.time() + DURATIONS[phase]
    timer.pausedRemaining = DURATIONS[phase]
    timer.lastUrgencySecond = nil
    save(timer)
end

local function tickUrgency(timer, seconds)
    if timer.phase ~= "work" or seconds <= 0 or seconds > URGENCY_START then
        return
    end

    local cadence = seconds <= FINAL_MINUTE and 1 or 5
    if seconds % cadence == 0 and timer.lastUrgencySecond ~= seconds then
        timer.lastUrgencySecond = seconds
        omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Tink.aiff" })
        save(timer)
    end
end

omniwm.timer({ everySeconds = 1 }, function()
    local timer = load()
    if not timer.running then
        return
    end

    local seconds = remaining(timer, os.time())
    if seconds == 0 then
        nextPhase(timer)
        return
    end

    tickUrgency(timer, seconds)
end)

omniwm.command("pomodoro-skip", function()
    nextPhase(load())
end, { fromWidgets = true })

omniwm.command("pomodoro-start-work", function()
    startPhase("work")
end, { fromWidgets = true })

omniwm.command("pomodoro-start-short-break", function()
    startPhase("shortBreak")
end, { fromWidgets = true })

omniwm.command("pomodoro-start-long-break", function()
    startPhase("longBreak")
end, { fromWidgets = true })
