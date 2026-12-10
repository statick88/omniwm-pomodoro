#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sandbox="$(mktemp -d)"
trap 'rm -rf "$sandbox"' EXIT

HOME="$sandbox" "$root/install.sh" >/dev/null
HOME="$sandbox" "$root/install.sh" >"$sandbox/second.out"
grep -q 'already installed and matches this release' "$sandbox/second.out"
test -f "$sandbox/.config/omniwm/shell/widgets/pomodoro/init.luau"
printf 'installer idempotency: OK\n'
