-- Add these commands to ~/.config/omniwm/init.luau.
-- `fromWidgets = true` is required: it explicitly authorizes the Pomodoro
-- OmniShell widget to invoke each command.

omniwm.command("pomodoro-work-finished", function()
    omniwm.notify("Focus session complete — time for a break.")
end, { fromWidgets = true })

omniwm.command("pomodoro-break-finished", function()
    omniwm.notify("Break complete — ready for the next focus session.")
end, { fromWidgets = true })
