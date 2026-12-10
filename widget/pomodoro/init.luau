interval = 1

local STORE_KEY = "pomodoro.v1"
local DURATIONS = { work = 25 * 60, shortBreak = 5 * 60, longBreak = 15 * 60 }
local URGENCY_START = 5 * 60
local FINAL_MINUTE = 60
local logo = omniwm.asset("@self/vermilion-focus.png")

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
    local remaining = tonumber(timer.pausedRemaining) or DURATIONS[phase]

    return {
        phase = phase,
        running = timer.running == true,
        endsAt = tonumber(timer.endsAt) or 0,
        pausedRemaining = math.max(0, remaining),
        sessions = math.max(0, math.floor(tonumber(timer.sessions) or 0)),
        lastUrgencySecond = tonumber(timer.lastUrgencySecond),
    }
end

local function save(timer)
    local ok, err = omniwm.store.set(STORE_KEY, timer)
    if not ok then
        omniwm.log("Pomodoro: unable to save timer state: " .. tostring(err))
    end
end

local function load()
    return normalize(omniwm.store.get(STORE_KEY))
end

local function durationFor(phase)
    return DURATIONS[phase]
end

local function titleFor(phase)
    if phase == "work" then
        return "Focus session"
    elseif phase == "longBreak" then
        return "Long break"
    end
    return "Short break"
end

local function iconFor(phase)
    if phase == "work" then
        return "timer"
    end
    return "cup.and.saucer.fill"
end

local function formatSeconds(seconds)
    local minutes = math.floor(seconds / 60)
    return string.format("%02d:%02d", minutes, seconds % 60)
end

local function remaining(timer, now)
    if timer.running then
        return math.max(0, math.ceil(timer.endsAt - now))
    end
    return timer.pausedRemaining
end

local function isUrgentWork(timer, seconds)
    return timer.phase == "work" and timer.running and seconds > 0 and seconds <= URGENCY_START
end

local function urgencyWave(seconds)
    if seconds <= FINAL_MINUTE and seconds % 2 == 0 then
        return "▁▂▁▇▁▂▁"
    end
    return "▁▂▁▆▁▂▁"
end

local function tickUrgency(timer, seconds)
    if not isUrgentWork(timer, seconds) then
        return
    end

    local cadence = seconds <= FINAL_MINUTE and 1 or 5
    if seconds % cadence == 0 and timer.lastUrgencySecond ~= seconds then
        timer.lastUrgencySecond = seconds
        omniwm.run("pomodoro-urgency-tick")
        save(timer)
    end
end

local function nextPhase(timer)
    if timer.phase == "work" then
        timer.sessions = timer.sessions + 1
        if timer.sessions % 4 == 0 then
            timer.phase = "longBreak"
        else
            timer.phase = "shortBreak"
        end
        omniwm.run("pomodoro-work-finished")
    else
        timer.phase = "work"
        omniwm.run("pomodoro-break-finished")
    end

    timer.running = false
    timer.endsAt = 0
    timer.pausedRemaining = durationFor(timer.phase)
    timer.lastUrgencySecond = nil
    save(timer)
end

local function synchronize(timer, now)
    if timer.running and remaining(timer, now) == 0 then
        nextPhase(timer)
    end
end

local function toggle(now)
    local timer = load()
    synchronize(timer, now)

    if timer.running then
        timer.pausedRemaining = remaining(timer, now)
        timer.running = false
        timer.endsAt = 0
    else
        timer.endsAt = now + timer.pausedRemaining
        timer.running = true
    end

    save(timer)
end

local function reset()
    local timer = defaultTimer()
    timer.sessions = load().sessions
    save(timer)
end

local function skip()
    local timer = load()
    nextPhase(timer)
end

function render(ctx)
    local timer = load()
    synchronize(timer, ctx.data.seconds)
    local seconds = remaining(timer, ctx.data.seconds)
    tickUrgency(timer, seconds)
    local urgent = isUrgentWork(timer, seconds)

    return ui.row{
        key = "pomodoro-bar",
        gap = 6,
        pad = 6,
        radius = 9,
        fill = "surface",
        help = titleFor(timer.phase) .. " — click to control",
        cursor = "pointer",
        onClick = ui.popout,
        ui.symbol{ name = iconFor(timer.phase), color = "accent", size = 14 },
        ui.text{ text = urgent and urgencyWave(seconds) or "", color = seconds <= FINAL_MINUTE and "accent" or "secondaryForeground", size = 10 },
        ui.text{ text = formatSeconds(seconds), style = "bold", reserve = "00:00" },
    }
end

function popout(ctx)
    local timer = load()
    synchronize(timer, ctx.data.seconds)
    local seconds = remaining(timer, ctx.data.seconds)
    local total = durationFor(timer.phase)
    local progress = math.max(0, math.min(1, 1 - seconds / total))
    local urgent = isUrgentWork(timer, seconds)
    local action = timer.running and "Pause" or "Start"

    return ui.column{
        key = "pomodoro-popout",
        gap = 12,
        pad = 16,
        radius = 16,
        fill = "surface",
        w = 280,
        ui.row{
            gap = 12,
            ui.image{ image = logo, w = 48, h = 48 },
            ui.column{
                gap = 2,
                ui.text{ text = "VERMILION FOCUS", style = "bold", size = 12, color = "accent" },
                ui.text{ text = titleFor(timer.phase), style = "bold", size = 18 },
                ui.text{ text = tostring(timer.sessions) .. " completed session" .. (timer.sessions == 1 and "" or "s"), color = "secondaryForeground", size = 12 },
            },
        },
        ui.text{ text = formatSeconds(seconds), style = "bold", size = 44 },
        ui.text{
            text = urgent and ("ECG  " .. urgencyWave(seconds) .. (seconds <= FINAL_MINUTE and "  FINAL MINUTE" or "  FINAL FIVE MINUTES")) or "",
            color = seconds <= FINAL_MINUTE and "accent" or "secondaryForeground",
            style = "bold",
            size = 12,
        },
        ui.box{ h = 8, radius = 4, fill = "secondaryForeground", w = 248,
            ui.box{ h = 8, radius = 4, fill = "accent", w = math.max(4, math.floor(248 * progress)) },
        },
        ui.row{
            gap = 8,
            ui.stack{
                key = "pomodoro-toggle",
                w = 116,
                h = 34,
                radius = 9,
                fill = "accent",
                cursor = "pointer",
                onClick = function(clickCtx, _event)
                    toggle(clickCtx.data.seconds)
                end,
                ui.text{ text = action, style = "bold" },
            },
            ui.stack{
                key = "pomodoro-skip",
                w = 116,
                h = 34,
                radius = 9,
                fill = "secondaryForeground",
                cursor = "pointer",
                onClick = function(_clickCtx, _event)
                    skip()
                end,
                ui.text{ text = "Skip", style = "bold" },
            },
        },
        ui.stack{
            key = "pomodoro-reset",
            h = 30,
            radius = 8,
            cursor = "pointer",
            onClick = function(_clickCtx, _event)
                reset()
            end,
            ui.text{ text = "Reset timer", color = "secondaryForeground", size = 12 },
        },
    }
end
