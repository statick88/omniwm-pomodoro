#!/usr/bin/env python3
"""Structural checks for the distributable OmniWM widget package."""

from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
WIDGET = ROOT / "widget" / "pomodoro"
SOURCE = WIDGET / "init.luau"
LOGO = WIDGET / "vermilion-focus.png"
COMMANDS = ROOT / "config" / "pomodoro-notifications.luau"
INSTALLER = ROOT / "install.sh"


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def png_dimensions(path: Path) -> tuple[int, int]:
    raw = path.read_bytes()
    require(raw[:8] == b"\x89PNG\r\n\x1a\n", "brand asset must be a PNG")
    require(raw[12:16] == b"IHDR", "brand asset must include a PNG IHDR chunk")
    return struct.unpack(">II", raw[16:24])


def main() -> None:
    source = SOURCE.read_text()
    commands = COMMANDS.read_text()
    readme = (ROOT / "README.md").read_text()

    for token in (
        "interval = 1",
        "omniwm.store.get(STORE_KEY)",
        "omniwm.store.set(STORE_KEY, timer)",
        "function render(ctx)",
        "function popout(ctx)",
        "pomodoro-work-finished",
        "pomodoro-break-finished",
        "pomodoro-urgency-tick",
        "URGENCY_START = 5 * 60",
        "FINAL_MINUTE = 60",
        "function tickUrgency(timer, seconds)",
        "@self/vermilion-focus.png",
    ):
        require(token in source, f"missing required widget integration: {token}")

    require("timer.phase == \"shortBreak\" or" not in source,
            "phase normalization must retain a phase string, not a boolean")
    require("return timer.phase == \"work\" and timer.running and seconds > 0 and seconds <= URGENCY_START" in source,
            "urgency effects must be limited to an active work session")
    require("local cadence = seconds <= FINAL_MINUTE and 1 or 5" in source,
            "urgency must switch from five-second ticks to one-second ticks")
    require("if seconds % cadence == 0 and timer.lastUrgencySecond ~= seconds then" in source,
            "urgency ticks must be de-duplicated across repeated renders")
    require('"ECG  "' in source,
            "the popout must display an ECG-style urgency indicator")
    require(source.count("fromWidgets") == 0,
            "widget must not self-authorize privileged commands")
    command_lines = [line for line in commands.splitlines() if not line.lstrip().startswith("--")]
    require(sum("fromWidgets = true" in line for line in command_lines) == 3,
            "both notification commands and the urgency tick must explicitly allow widget calls")
    require(commands.count("omniwm.notify(") == 2,
            "both phase transitions must produce a macOS notification")
    require("pomodoro-urgency-tick" in commands,
            "the urgency tick must use a configuration command bridge")
    require("os.execute" not in commands,
            "configuration must use OmniWM's direct launch API, never a shell")
    require('omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Tink.aiff" })' in commands,
            "urgency ticks must directly launch the macOS built-in Tink sound")
    require('omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Glass.aiff" })' in commands,
            "work completion must directly launch the macOS built-in Glass alarm")
    require(commands.count("omniwm.command(") == 3,
            "only work completion, break completion, and urgency commands are registered")
    require("every 5 seconds from 5:00 through 1:01" in readme,
            "README must document the five-minute urgency cadence")
    require("every second from 1:00 to completion" in readme,
            "README must document the final-minute urgency cadence")
    require(INSTALLER.stat().st_mode & 0o111,
            "installer must be executable")

    width, height = png_dimensions(LOGO)
    require((width, height) == (128, 128), "brand asset must be 128×128")
    print("package structure: OK")


if __name__ == "__main__":
    try:
        main()
    except (AssertionError, OSError) as error:
        print(f"package structure: FAILED — {error}", file=sys.stderr)
        raise SystemExit(1)
