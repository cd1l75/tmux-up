#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

set +e
"$ROOT/bin/tmux-up" --help >/dev/null 2>&1
[[ $? -eq 0 ]] || fail "--help exits 0"

"$ROOT/bin/tmux-up" --nope >/dev/null 2>&1
[[ $? -eq 2 ]] || fail "unknown flag exits 2"

"$ROOT/bin/tmux-up" --layout >/dev/null 2>&1
[[ $? -eq 2 ]] || fail "missing value exits 2"
set -e

printf 'ok: edge cases passed\n'
