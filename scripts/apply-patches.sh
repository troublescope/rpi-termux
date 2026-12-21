#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REF=${1:?usage: scripts/apply-patches.sh <upstream-ref>}
BUILD="$ROOT/build"
if [[ -e "$BUILD" ]]; then
  echo "apply-patches: $BUILD already exists; move it aside before applying" >&2
  exit 2
fi
cleanup_on_exit() {
  local status=$?
  if (( status != 0 )); then
    git -C "$BUILD" am --abort >/dev/null 2>&1 || true
  fi
  exit "$status"
}
trap cleanup_on_exit EXIT
mkdir -p "$BUILD"
git clone --filter=blob:none --quiet https://github.com/bigfish1913/pi-rust "$BUILD"
git -C "$BUILD" fetch --tags --force --quiet origin
git -C "$BUILD" checkout --quiet --detach "$REF"
git -C "$BUILD" config user.name 'rpi-termux patch application'
git -C "$BUILD" config user.email 'rpi-termux@localhost'
git -C "$BUILD" config core.hooksPath /dev/null
BASE=$(git -C "$BUILD" rev-parse HEAD)
printf '%s\n' "$BASE" > "$BUILD/.rpi-patch-base"
printf '%s\n' "$REF" > "$BUILD/.rpi-patch-ref"
for patch in "$ROOT"/patches/*.patch; do
  echo "apply-patches: $(basename "$patch")"
  if ! git -C "$BUILD" am --3way --keep-non-patch "$patch" >"$BUILD/.rpi-am.log" 2>&1; then
    echo "apply-patches: failed patch $(basename "$patch")" >&2
    echo 'conflicting files:' >&2
    git -C "$BUILD" diff --name-only --diff-filter=U >&2 || true
    echo 'git am log:' >&2
    cat "$BUILD/.rpi-am.log" >&2
    exit 1
  fi
done
while IFS= read -r -d '' overlay; do
  relative=${overlay#"$ROOT/overlay/"}
  target="$BUILD/$relative"
  if [[ -e "$target" ]]; then
    echo "apply-patches: overlay collision: $relative already exists" >&2
    exit 1
  fi
  mkdir -p "$(dirname "$target")"
  cp -p "$overlay" "$target"
done < <(find "$ROOT/overlay" -type f -print0 | sort -z)
printf '%s\n' "$BASE" > "$BUILD/.rpi-patch-base"
echo "apply-patches: patched checkout ready at $BUILD"
