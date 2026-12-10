# Vermilion Focus for OmniWM

A native [OmniShell](https://omniwm.app/omnishell/guides/first-widget/) Pomodoro widget for OmniWM. It places a compact session timer in the Workspace Bar and opens a branded control panel on click.

![Vermilion Focus logo](widget/pomodoro/vermilion-focus.png)

## Features

- Standard Pomodoro cycle: **25-minute work**, **5-minute short break**, and a **15-minute long break after every four work sessions**.
- Start, pause, skip, and reset controls.
- Timer state saved through OmniShell durable storage, surviving widget reloads and OmniWM restarts.
- Native macOS notifications at the end of a work session or break.
- Progressive work-session urgency: an ECG-style indicator and a `Tink` tick every 5 seconds from 5:00 through 1:01, then a tick every second from 1:00 to completion; a `Glass` alarm plays when work completes.
- A compact bar view and a branded popout panel.

## Requirements

- macOS with OmniWM **0.9.0 or later**.
- OmniShell enabled and the Workspace Bar visible.

## Install

```bash
git clone https://github.com/statick88/omniwm-pomodoro.git
cd omniwm-pomodoro
./install.sh
```

The installer deliberately refuses to overwrite an existing `pomodoro` widget.

### Enable completion notifications and sounds

OmniShell widgets are not allowed to invoke arbitrary shell commands. OmniWM provides the supported bridge: a command registered in its configuration with `fromWidgets = true`.

1. Open `~/.config/omniwm/init.luau` (create it if it does not exist).
2. Copy the contents of [`config/pomodoro-notifications.luau`](config/pomodoro-notifications.luau) into that file.
3. Save the file. OmniWM reloads it automatically.

The command bridge preserves the macOS notifications on completed work and break phases. It also uses macOS’s built-in `/usr/bin/afplay` to play `/System/Library/Sounds/Tink.aiff` for work-session urgency and `/System/Library/Sounds/Glass.aiff` when work completes. Ticks and the ECG-style indicator run only during an active work session: every 5 seconds from 5:00 through 1:01, then every second from 1:00 to completion. Breaks remain silent apart from their existing completion notification.

### Add the widget to the bar

1. Open **OmniWM → Settings → Styles & Widgets → Bar**.
2. Select **Add Widget…**.
3. Select **pomodoro**, choose a bar group, and add it.
4. Click the timer to open the controls.

## Use

| Action | Result |
| --- | --- |
| Click the bar timer | Open the control panel |
| Start / Pause | Begin or pause the active phase |
| Skip | End the active phase and move to the next one |
| Reset timer | Return to a fresh 25-minute work session and retain the session count |

## Development and diagnostics

Widget source: [`widget/pomodoro/init.luau`](widget/pomodoro/init.luau).

After installation, inspect its load state and errors with:

```bash
omniwmctl query shell-widgets
```

For configuration errors, open OmniWM’s status menu or **Settings → Keyboard Shortcuts**. The `init.luau` configuration documentation explains the command bridge and its diagnostics: <https://omniwm.app/config/init-luau/>.

## License

MIT. See [LICENSE](LICENSE).
