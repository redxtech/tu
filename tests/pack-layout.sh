#!/usr/bin/env bash
set -euo pipefail

: "${TWU_PACKAGE:?TWU_PACKAGE must point to the wrapped Neovim package}"

pack_dir=$(find "$TWU_PACKAGE" -mindepth 1 -maxdepth 1 -type d -name '*-packdir' -print -quit)
[[ -n "$pack_dir" ]]
pack_root="$pack_dir/pack/myNeovimPackages"
start_dir="$pack_root/start"
opt_dir="$pack_root/opt"

[[ -d "$start_dir" ]]
[[ -d "$opt_dir" ]]

start_names=$(mktemp)
opt_names=$(mktemp)
duplicates=$(mktemp)
trap 'rm -f "$start_names" "$opt_names" "$duplicates"' EXIT

find "$start_dir" -mindepth 1 -maxdepth 1 -printf '%f\n' | sort -u >"$start_names"
find "$opt_dir" -mindepth 1 -maxdepth 1 -printf '%f\n' | sort -u >"$opt_names"
comm -12 "$start_names" "$opt_names" >"$duplicates"

if [[ -s "$duplicates" ]]; then
  echo 'plugins present in both pack/start and pack/opt:' >&2
  cat "$duplicates" >&2
  exit 1
fi

: "${TWU_BINARY:=tu}"
[[ -x "$TWU_PACKAGE/bin/$TWU_BINARY" ]]
[[ $(find "$TWU_PACKAGE/bin" -mindepth 1 -maxdepth 1 | wc -l) -eq 1 ]]
