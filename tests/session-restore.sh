#!/usr/bin/env bash
set -euo pipefail

: "${TU_PACKAGE:?TU_PACKAGE must point to the wrapped Neovim package}"

export HOME="$TMPDIR/home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_DATA_HOME="$HOME/.local/share"
unset NVIM

project="$HOME/Code/session-repro"
first="$project/first.md"
second="$project/second.md"
mkdir -p "$project" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu"
printf '# First\n\nfirst\n' > "$first"
printf '# Second\n\nsecond\n' > "$second"

(
  cd "$HOME"
  "$TU_PACKAGE/bin/tu" --headless \
    '+NeovimProjectLoad ~/Code/session-repro' \
    "+edit $first" \
    "+tabedit $second" \
    '+tabprevious' \
    '+qall'
)

session_count=$(find "$XDG_DATA_HOME/tu/neovim-sessions" -type f 2>/dev/null | wc -l)
if [[ "$session_count" -lt 1 ]]; then
  echo 'session restore setup failed: no session was saved' >&2
  exit 1
fi

assert_restored() {
  local cwd=$1
  local data_home=$2

  (
    cd "$cwd"
    XDG_DATA_HOME="$data_home" TU_FIRST_BUFFER="$first" TU_SECOND_BUFFER="$second" \
      timeout 30 "$TU_PACKAGE/bin/tu" --headless \
        "+luafile ${TU_SESSION_RESTORE_TEST:?TU_SESSION_RESTORE_TEST is not set}" \
        '+sleep 100m'
  )
}

recent_data_home="$XDG_DATA_HOME"
project_data_home="$TMPDIR/project-data"
mkdir -p "$project_data_home/tu"
cp -r "$recent_data_home/tu/neovim-sessions" "$project_data_home/tu/"

assert_restored "$HOME" "$recent_data_home"
assert_restored "$project" "$project_data_home"
