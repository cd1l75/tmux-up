# tmux-up

Versioned tmux layouts with a single bootstrap entry, `bin/tmux-up`. A layout is a small JSON file under `layouts/`, so a workspace change shows up as a reviewable diff instead of a remembered key sequence.

## Quick start

```
git clone https://github.com/cd1l75/tmux-up.git
cd tmux-up
bin/tmux-up --layout dev
```

Print the calls first when you are unsure what a layout will do:

```
$ bin/tmux-up --layout dev --dry-run
tmux new-session -d -s dev
tmux new-window -t dev -n edit
tmux select-layout -t dev:edit tiled
tmux send-keys -t dev:edit nvim Enter
tmux new-window -t dev -n shell
tmux split-window -t dev:shell
tmux select-layout -t dev:shell tiled
```

## Flags

| Flag | Value | Default | Behaviour |
| --- | --- | --- | --- |
| `--layout` | name or path | none | required unless `--list` |
| `--layouts-dir` | directory | `./layouts` | where bare names resolve |
| `--session` | string | layout value | override the session name |
| `--dry-run` | none | off | print, never call tmux |
| `--list` | none | off | file name plus window count |
| `-h`, `--help` | none | off | usage text |

## Layout format

```json
{
  "session": "dev",
  "windows": [
    { "name": "edit", "command": "nvim", "panes": 1 },
    { "name": "shell", "command": "", "panes": 2 }
  ]
}
```

Each window needs `name`; `command` and `panes` are optional and default to empty and 1. Values cannot contain spaces, because the reader strips whitespace before walking the objects.

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | session created or listing printed |
| 2 | bad or missing flag |
| 3 | layout file not readable |
| 4 | tmux not found on PATH |

## Tests

```
tests/run.sh
```

The suite puts a stub `tmux` on PATH, records the calls in a log file, and checks the dry-run output, the listing and the missing-layout exit code.
