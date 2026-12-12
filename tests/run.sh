#!/usr/bin/env bash
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
  printf 'not ok: %s\n' "$1" >&2
  exit 1
}

mkdir -p "$TMP/bin"
cat > "$TMP/bin/tmux" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "${TMUX_LOG:?}"
STUB
chmod +x "$TMP/bin/tmux"

export TMUX_LOG=$TMP/tmux.log
export PATH=$TMP/bin:$PATH

out=$("$ROOT/bin/tmux-up" --layout dev --dry-run)
[[ $out == *"new-session -d -s dev"* ]] || fail "dry run creates dev session"
[[ $out == *"send-keys -t dev:edit nvim Enter"* ]] || fail "dry run sends editor command"
[[ $out == *"split-window -t dev:shell"* ]] || fail "dry run splits shell window"

"$ROOT/bin/tmux-up" --layout monitor
grep -q "new-session -d -s monitor" "$TMUX_LOG" || fail "monitor session recorded"
grep -q "split-window -t monitor:top" "$TMUX_LOG" || fail "monitor split recorded"

listed=$("$ROOT/bin/tmux-up" --list)
[[ $listed == *"dev.json"* ]] || fail "list shows dev layout"
[[ $listed == *"monitor.json"* ]] || fail "list shows monitor layout"

set +e
"$ROOT/bin/tmux-up" --layout missing --dry-run >/dev/null 2>&1
code=$?
set -e
[[ $code -eq 3 ]] || fail "missing layout exits 3"

# shellcheck source=lib/layout.sh
. "$ROOT/lib/layout.sh"
raw=$(layout_compact "$ROOT/layouts/dev.json")
[[ $(layout_session "$raw") == dev ]] || fail "session key parsed"

printf 'ok: layout suite passed\n'
