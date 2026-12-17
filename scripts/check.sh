#!/usr/bin/env bash
# Every cargo call goes through cargo-slot (max 2 heavy compiles machine-wide).
set -euo pipefail
cd "$(dirname "$0")/.."
SLOT="${CARGO_SLOT:-$(command -v cargo-slot || true)}"
[ -x "$SLOT" ] || SLOT=""   # CI and other machines run cargo directly

$SLOT cargo fmt --all -- --check
$SLOT cargo clippy --workspace --all-targets --all-features -- -D warnings
$SLOT cargo test --workspace --all-features
$SLOT cargo check -p coded-error --no-default-features

# no_std: without features that need std the crate must build for a target with no std.
# A missing target is a failure, not a skip: this script installs nothing, so install it
# first. NO_STD_TARGET exists so the failure path can be tried with a missing target.
TARGET="${NO_STD_TARGET:-thumbv7em-none-eabihf}"
if ! command -v rustup >/dev/null || ! rustup target list --installed | grep -qx "$TARGET"; then
    echo "no_std target $TARGET is not installed: run 'rustup target add $TARGET' (this script installs nothing), then run it again" >&2
    exit 1
fi
$SLOT cargo check -p coded-error --no-default-features --target "$TARGET"
for f in serde grpc http mcp acp cli proto sqlx; do
    $SLOT cargo check -p coded-error --no-default-features --features "$f"
done

# Version ranges: test both ends of each, pinned explicitly. The lockfile
# resolves to the highest match on first generation, so never assume a version.
BAK="$(mktemp -d)/Cargo.lock"
cp Cargo.lock "$BAK"
trap 'cp "$BAK" Cargo.lock' EXIT
range_check() {  # crate, lowest version, feature(s), test target
    $SLOT cargo update -p "$1" --precise "$2"
    $SLOT cargo test -p coded-error --features "$3" --test "$4"
    $SLOT cargo update -p "$1"   # back up to the highest allowed
    $SLOT cargo test -p coded-error --features "$3" --test "$4"
}
range_check tonic 0.13.1 grpc grpc
range_check prost 0.13.5 proto proto_sqlx
range_check rmcp 1.1.0 mcp mcp
