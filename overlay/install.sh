#!/data/data/com.termux/files/usr/bin/sh
# Install the aarch64 Termux build from this repository's GitHub release.
set -eu

REPO=${RPI_UPDATE_REPO:-troublescope/rpi-termux}
PREFIX=${PREFIX:-/data/data/com.termux/files/usr}
fail() { printf 'rpi install: %s\n' "$*" >&2; exit 1; }
[ -n "${TERMUX_VERSION:-}" ] || fail 'this installer supports Termux on Android only'
[ "$(uname -m)" = aarch64 ] || fail "only aarch64 Termux is supported (found $(uname -m))"
for command in curl tar awk install mkdir mv rm; do
  command -v "$command" >/dev/null 2>&1 || fail "required command not found: $command (install it with pkg install $command)"
done
if command -v sha256sum >/dev/null 2>&1; then SHA256SUM=sha256sum
elif command -v shasum >/dev/null 2>&1; then SHA256SUM='shasum -a 256'
else fail 'install sha256sum or shasum with pkg before installing'; fi
TAG=${RPI_VERSION:-}
[ -n "$TAG" ] || TAG=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1) || true
[ -n "$TAG" ] || fail 'could not determine the latest release tag; set RPI_VERSION=vX.Y.Z-termux.N'
case "$TAG" in v*) ;; *) TAG="v$TAG" ;; esac
case "$TAG" in v[0-9]*-termux.[0-9]*) ;; *) fail "invalid Termux release tag: $TAG" ;; esac
ASSET="rpi-${TAG}-aarch64-linux-android.tar.gz"
BASE_URL="https://github.com/$REPO/releases/download/$TAG"
tmp=$(mktemp -d "${TMPDIR:-$PREFIX/tmp}/rpi-install.XXXXXX") || fail 'could not create a temporary directory'
trap 'rm -rf "$tmp"' 0 1 2 15
curl -fsSL -o "$tmp/$ASSET" "$BASE_URL/$ASSET" || fail "could not download $ASSET"
curl -fsSL -o "$tmp/SHA256SUMS" "$BASE_URL/SHA256SUMS" || fail 'could not download SHA256SUMS'
expected=$(awk -v file="$ASSET" '$2 == file { print $1; exit }' "$tmp/SHA256SUMS")
[ -n "$expected" ] || fail "SHA256SUMS has no entry for $ASSET"
actual=$($SHA256SUM "$tmp/$ASSET" | awk '{ print $1 }')
[ "$actual" = "$expected" ] || fail "checksum mismatch for $ASSET"
mkdir "$tmp/extract"
tar -xzf "$tmp/$ASSET" -C "$tmp/extract" rpi || fail 'archive does not contain rpi'
install_dir="$PREFIX/bin"
mkdir -p "$install_dir" || fail "cannot create $install_dir; check Termux permissions"
install -m 755 "$tmp/extract/rpi" "$install_dir/rpi.new.$$" || fail "cannot write to $install_dir; install the .deb with apt instead"
mv -f "$install_dir/rpi.new.$$" "$install_dir/rpi" || fail "cannot replace $install_dir/rpi; install the .deb with apt instead"
printf 'Installed rpi %s to %s/rpi\n' "$TAG" "$install_dir"
