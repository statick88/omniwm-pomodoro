-- Add these commands to ~/.config/omniwm/init.luau.
-- `fromWidgets = true` is required: it explicitly authorizes the Pomodoro
-- OmniShell widget to invoke each command. Sound playback remains in OmniWM's
-- configuration; the widget itself never executes a shell command.

omniwm.command("pomodoro-work-finished", function()
    omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Glass.aiff" })
    omniwm.notify("Focus session complete — time for a break.")
end, { fromWidgets = true })

omniwm.command("pomodoro-break-finished", function()
    omniwm.notify("Break complete — ready for the next focus session.")
end, { fromWidgets = true })

omniwm.command("pomodoro-urgency-tick", function()
    omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Tink.aiff" })
end, { fromWidgets = true })
