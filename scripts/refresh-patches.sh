#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
BUILD="$ROOT/build"
BASE=$(cat "$BUILD/.rpi-patch-base" 2>/dev/null || true)
[[ -d "$BUILD/.git" && "$BASE" =~ ^[0-9a-f]{40}$ ]] || { echo 'refresh-patches: build/ must be an applied checkout' >&2; exit 2; }
[[ -z "$(git -C "$BUILD" status --porcelain --untracked-files=no)" ]] || { echo 'refresh-patches: commit or stash tracked edits in build/ first' >&2; exit 2; }
paths=(
  'Cargo.toml' 'crates/rpi-tools/src/lib.rs' 'crates/rpi-cli/src/host/area.rs' 'crates/rpi-cli/src/local_host.rs' 'crates/rpi-cli/src/interactive_tui/run.rs'
  'crates/rpi-cli/src/args.rs' 'crates/rpi-cli/src/interactive_tui.rs' 'crates/rpi-cli/src/interactive_tui/settings.rs' 'crates/rpi-cli/src/interactive_tui/tests.rs' 'crates/rpi-cli/src/key_trace.rs' 'crates/rpi-cli/src/lib.rs' 'crates/rpi-cli/src/settings.rs' 'crates/rpi-cli/src/tui_shell.rs' 'crates/rpi-tui/src/terminal.rs' 'crates/rpi-tui/src/tui_alt_screen.rs'
  'crates/rpi-tui/src/keybindings.rs' 'crates/rpi-tui/src/keys.rs' 'crates/rpi-cli/src/transcript_navigation.rs'
  'crates/rpi-tools/src/file_io_tests.rs' 'crates/rpi-tools/src/os_env.rs' 'crates/rpi-tools/src/tools/bash.rs' 'crates/rpi-tools/src/tools/edit.rs' 'crates/rpi-tools/src/tools/read.rs' 'crates/rpi-tools/src/tools/read_preview.rs' 'crates/rpi-tools/src/tools/write.rs' 'crates/rpi-tools/tests/read_truncation.rs'
  'crates/rpi-cli/src/updates.rs' 'crates/rpi-cli/tests/self_update_cli.rs' 'crates/rpi-plugin-sdk/src/lib.rs'
)
subjects=(
  'termux compat' 'mouse setting' 'key bindings' 'tools efficiency' 'self update'
)
for i in {0..4}; do
  case "$i" in
    0) selected=("${paths[@]:0:5}");;
    1) selected=("${paths[@]:5:10}");;
    2) selected=("${paths[@]:15:3}");;
    3) selected=("${paths[@]:18:8}");;
    4) selected=("${paths[@]:26:3}");;
  esac
  out="$ROOT/patches/000$((i+1))-$(printf '%s' "${subjects[$i]}" | tr ' ' '-').patch"
  tmp="$out.tmp"
  {
    printf 'From %s Mon Sep 17 00:00:00 2001\n' "$(git -C "$BUILD" rev-parse HEAD)"
    printf 'From: rpi-termux patch refresh <rpi-termux@localhost>\nSubject: [PATCH] %s\n\n' "${subjects[$i]}"
    git -C "$BUILD" diff --binary --full-index "$BASE" -- "${selected[@]}"
  } > "$tmp"
  mv "$tmp" "$out"
done
printf '%s\n' 'refresh-patches: regenerated five patch files from build/'
