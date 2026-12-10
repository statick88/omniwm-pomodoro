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
        'local STORE_KEY = "pomodoro.v1"',
        "omniwm.store.get(STORE_KEY)",
        "omniwm.store.set(STORE_KEY, timer)",
        "function render(ctx)",
        "function popout(ctx)",
        "@self/vermilion-focus.png",
        'omniwm.invokeFlexCommand("pomodoro-skip")',
        "FINAL_MINUTE = 60",
    ):
        require(token in source, f"missing required widget integration: {token}")

    require("timer.phase == \"shortBreak\" or" not in source,
            "phase normalization must retain a phase string, not a boolean")
    require("omniwm.after(" not in source,
            "the widget must never schedule automatic effects")
    require(source.count("omniwm.run(") == 0,
            "widget commands must not dispatch configuration commands as shell actions")
    require(source.count("omniwm.invokeFlexCommand(") == 4,
            "each configuration control must use the OmniShell Flex-command bridge")
    require('if seconds == 0 then\n            return' in source,
            "an expired session must remain owned by the configuration controller")
    for forbidden in (
        "function tickUrgency",
        "function nextPhase",
        "pomodoro-work-finished",
        "pomodoro-break-finished",
        "pomodoro-urgency-tick",
    ):
        require(forbidden not in source,
                f"automatic effect ownership must remain in configuration: {forbidden}")
    require('return timer.phase == "work" and timer.running and seconds > 0 and seconds <= FINAL_MINUTE' in source,
            "the visual pulse must be limited to the final minute of active work")
    require('if phase == "longBreak" then\n        return "bed.double.fill"' in source,
            "long breaks must have their own visual language")
    require('return "LONG"' in source and 'return "BREAK"' in source,
            "breaks must have a compact text emphasis in the bar")
    require("local function resetPhase()" in source,
            "the popup must offer a reset for only the active phase")
    require("local function addFiveMinutes(now)" in source,
            "the popup must offer a five-minute extension")
    require('text = "Reset phase"' in source and 'text = "+5 min"' in source,
            "the phase controls must be exposed in the popup")
    for phase_command in ("pomodoro-skip", "pomodoro-start-work", "pomodoro-start-short-break", "pomodoro-start-long-break"):
        require(f'omniwm.invokeFlexCommand("{phase_command}")' in source,
                "each configuration command must use the authorized Flex-command bridge")
    require('"FINAL FIVE MINUTES"' not in source,
            "the widget must not show a five-minute ECG visual")

    for token in (
        'local STORE_KEY = "pomodoro.v1"',
        "omniwm.timer({ everySeconds = 1 }",
        "omniwm.store.get(STORE_KEY)",
        "omniwm.store.set(STORE_KEY, timer)",
        "function tickUrgency(timer, seconds)",
        "function nextPhase(timer)",
        'omniwm.command("pomodoro-skip"',
        "function startPhase(phase)",
        "URGENCY_START = 5 * 60",
        "FINAL_MINUTE = 60",
    ):
        require(token in commands, f"missing required configuration controller: {token}")
    require("local cadence = seconds <= FINAL_MINUTE and 1 or 5" in commands,
            "urgency must switch from five-second ticks to one-second ticks")
    require("if seconds % cadence == 0 and timer.lastUrgencySecond ~= seconds then" in commands,
            "urgency ticks must be de-duplicated across configuration callbacks")
    require("timer.phase ~= \"work\" or seconds <= 0 or seconds > URGENCY_START" in commands,
            "urgency ticks must be limited to active work-session urgency")
    require(commands.count("omniwm.command(") == 4,
            "skip and all three manual phase jumps must be registered")
    command_lines = [line for line in commands.splitlines() if not line.lstrip().startswith("--")]
    require(sum("fromWidgets = true" in line for line in command_lines) == 4,
            "skip and each manual phase jump must explicitly allow widget calls")
    require("timer.running = true" in commands and "timer.endsAt = os.time() + DURATIONS[phase]" in commands,
            "manual phase jumps must immediately start a full selected phase")
    require(commands.count("omniwm.notify(") == 2,
            "both automatic phase transitions must produce a macOS notification")
    require("os.execute" not in commands,
            "configuration must use OmniWM's direct launch API, never a shell")
    require('omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Tink.aiff" })' in commands,
            "urgency ticks must directly launch the macOS built-in Tink sound")
    require('omniwm.launch({ "/usr/bin/afplay", "/System/Library/Sounds/Glass.aiff" })' in commands,
            "work completion must directly launch the macOS built-in Glass alarm")
    require("every 5 seconds from 5:00 through 1:01" in readme,
            "README must document the five-minute urgency cadence")
    require("every second from 1:00 to completion" in readme,
            "README must document the final-minute urgency cadence")
    require("every-second controller" in readme,
            "README must document that configuration owns automatic effects")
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
