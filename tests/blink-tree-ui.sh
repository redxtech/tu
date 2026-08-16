#!/usr/bin/env bash
set -euo pipefail

: "${TU_PACKAGE:?TU_PACKAGE must point to the wrapped Neovim package}"
: "${TU_BLINK_TREE_UI_TEST:?TU_BLINK_TREE_UI_TEST must point to the RPC test}"
: "${TU_PYTHON_HOST:?TU_PYTHON_HOST must point to a Python executable with pynvim}"

export HOME="$TMPDIR/home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_DATA_HOME="$HOME/.local/share"
unset NVIM

project="$HOME/Code/blink-tree-ui"
target="$project/session.md"
mkdir -p "$project" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME" "$XDG_DATA_HOME/tu"
printf '# Session\n' > "$target"

(
  cd "$HOME"
  "$TU_PACKAGE/bin/tu" --headless \
    '+NeovimProjectLoad ~/Code/blink-tree-ui' \
    "+edit $target" \
    '+qall'
)

TU_BLINK_TREE_PROJECT='~/Code/blink-tree-ui' \
TU_PACKAGE="$TU_PACKAGE" \
  timeout 30 "$TU_PYTHON_HOST" "$TU_BLINK_TREE_UI_TEST"
