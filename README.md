# rpi-termux

This repository tracks `bigfish1913/pi-rust` as a patch series and builds one
Termux only `aarch64-linux-android` binary. It stores no upstream source. The
workflow fetches upstream, applies `patches/*.patch` with `git am --3way`,
copies `overlay/`, runs the Linux workspace checks and tests in Actions, then
builds and releases the Android binary.

The source branch used for the patches is documented in
[`docs/patch-provenance.md`](docs/patch-provenance.md). `UPSTREAM_VERSION` is
empty until the first successful release.

## Install on Termux

On a 64 bit Android Termux installation:

```sh
curl -fsSL https://raw.githubusercontent.com/troublescope/rpi-termux/main/overlay/install.sh | sh
```

The installer requires `TERMUX_VERSION`, checks the aarch64 architecture,
downloads the release archive, verifies its entry in `SHA256SUMS`, and installs
`rpi` under `$PREFIX/bin`. A `.deb` asset is also published for apt/dpkg:

```sh
pkg install ./rpi_<version>_aarch64.deb
```

## Updates

`rpi update` is available on Termux only. Use `rpi update --check` to check
without changing the binary; it exits 10 when an update is available. Use
`rpi update --version v1.4.0-termux.1` to select a release or downgrade, and
`rpi update --rollback` to restore `rpi.bak`. Updates verify `SHA256SUMS`, keep
the old executable as `rpi.bak`, and replace the current executable
atomically. `RPI_UPDATE_REPO=owner/repository` overrides the repository chosen
at build time. `GITHUB_TOKEN` can raise the GitHub API rate limit.

Termux release tags are compared as `(upstream semver, numeric Termux build)`;
`v1.4.0-termux.10` therefore sorts after `v1.4.0-termux.9`. `rpi --version`
shows the full `RPI_BUILD_TAG` embedded by the release build.

## Mouse and keyboard

Mouse tracking defaults off in Termux and on elsewhere. A saved `terminal.mouse`
setting wins over the platform default. Settings contains a **Mouse support**
toggle with the hint: “Turn off if the on-screen keyboard does not open on tap
(Termux)”. `--no-mouse` and `NO_MOUSE=1` disable tracking for the run. Mouse
capture is disabled during normal exit, panic cleanup, and SIGINT/SIGTERM
handling.

Termux key parsing accepts the common arrow, Home/End, Page Up/Page Down,
modifier, and function key sequences. When the input is empty and the transcript
is scrolled up, Down jumps to the latest message. Set `RPI_KEYDEBUG=1` to append
raw key diagnostics to `$TMPDIR/rpi-keys.log`; set it to a path to choose a log
file. The log is intended for troubleshooting terminal input and does not log
clipboard contents.

## Upstream conflicts

Run `scripts/apply-patches.sh <ref>`. If upstream changes a touched hunk, the
script prints the patch name, conflicting files, and `git am` log, then aborts
cleanly. Resolve the change in `build/`, commit the tracked fix, and run
`scripts/refresh-patches.sh`. Test the refreshed series against both the
upstream tag and live commit before pushing.

The supported local check is:

```sh
(cd build && cargo check --workspace --locked)
```

Tests, the Android build, packaging, and release publication run in GitHub
Actions.
