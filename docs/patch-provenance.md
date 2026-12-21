# Patch provenance

The patches are derived from `/data/home/pi-rust-old`, branch
`sync/upstream-2026-12-21` (`myfork/main`), commit
`89336ecd908347b69fb067a90960a3e9773a21f0`. The old clone's `origin` was
refreshed before extraction; live upstream `main` was
`7a7d446ba1f267e881863c19713c1393b924dc9a`.

The Termux changes were identified from the old branch's Termux work relative
to the upstream tree at `c7f44022e2ffbcdbf09b1c831a366f72abc93c53`, which is the
common tree base of upstream tag `v1.4.0` and the checked out work. The old
branch also contained unrelated release workflows, Docker scripts, fork
specific extension URLs, documentation churn, and session directory changes.
Those are omitted. The session directory changes were not needed for atomic
writes, so they were not kept.

`terminal_guard.rs` is an overlay because it adds a source file. All other
Rust changes modify files already present in upstream and are carried by the
five ordered patches.
