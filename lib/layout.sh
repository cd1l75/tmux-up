#!/usr/bin/env bash
# JSON layout helpers shared by bin/tmux-up and the test suite.
# The reader is deliberately small: it strips whitespace and walks the
# window objects, so layout values must not contain spaces.

layout_compact() {
  local file=$1
  tr -d ' \t\r\n' < "$file"
}

layout_session() {
  local raw=$1
  if [[ $raw != *'"session":"'* ]]; then
    return 1
  fi
  raw=${raw#*'"session":"'}
  printf '%s\n' "${raw%%'"'*}"
}

layout_windows() {
  local raw=$1 rest entry name command panes
  rest=$raw
  while [[ $rest == *'"name":"'* ]]; do
    rest=${rest#*'"name":"'}
    name=${rest%%'"'*}
    entry=${rest%%'}'*}
    command=""
    if [[ $entry == *'"command":"'* ]]; then
      command=${entry#*'"command":"'}
      command=${command%%'"'*}
    fi
    panes=1
    if [[ $entry == *'"panes":'* ]]; then
      panes=${entry#*'"panes":'}
      panes=${panes%%,*}
      panes=${panes//[!0-9]/}
      if [[ -z $panes ]]; then
        panes=1
      fi
    fi
    rest=${rest#*'}'}
    printf '%s|%s|%s\n' "$name" "$command" "$panes"
  done
}
