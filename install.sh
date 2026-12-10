#!/usr/bin/env bash
set -euo pipefail

widget_root="${HOME}/.config/omniwm/shell/widgets"
target="${widget_root}/pomodoro"
source_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/widget/pomodoro"

if [[ -e "$target" ]]; then
  if diff -qr "$source_dir" "$target" >/dev/null; then
    printf 'Pomodoro is already installed and matches this release: %s\n' "$target"
    exit 0
  fi

  printf 'Refusing to overwrite existing widget: %s\n' "$target" >&2
  printf 'Back it up or remove it, then run this installer again.\n' >&2
  exit 1
fi

mkdir -p "$widget_root"
cp -R "$source_dir" "$target"
printf 'Installed the Pomodoro widget at %s\n' "$target"
printf 'Next: copy config/pomodoro-notifications.luau into ~/.config/omniwm/init.luau to enable notifications and urgency sounds, then add “pomodoro” in Settings > Styles & Widgets > Bar.\n'
