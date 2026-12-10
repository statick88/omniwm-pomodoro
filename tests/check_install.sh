#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox="$(mktemp -d)"
trap 'rm -rf "$sandbox"' EXIT

HOME="$sandbox" "$root/install.sh" >"$sandbox/first.out"
grep -q 'notifications and urgency sounds' "$sandbox/first.out"
HOME="$sandbox" "$root/install.sh" >"$sandbox/second.out"
grep -q 'already installed and matches this release' "$sandbox/second.out"
test -f "$sandbox/.config/omniwm/shell/widgets/pomodoro/init.luau"
printf 'installer idempotency: OK\n'
