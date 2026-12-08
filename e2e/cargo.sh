#!/bin/bash
# Real `cargo` CLI e2e: pull a crate through the single-protocol cargo (sparse)
# registry, assert the CAS grew. Uses a throwaway CARGO_HOME so it is hermetic.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BIN="${REGISTRY_BIN:-$HERE/../bin/cargo-registry}"
BASE="${BASE:-http://127.0.0.1:18080}"
DATA="$(mktemp -d)"; W="$(mktemp -d)"
trap 'kill ${REG:-0} 2>/dev/null; rm -rf "$DATA" "$W"' EXIT
"$BIN" -listen "${BASE#http://}" -data "$DATA" -self-base "$BASE" -upstream-proxy "${HTTPS_PROXY:-}" >/tmp/cargo-e2e.log 2>&1 &
REG=$!
for i in $(seq 1 30); do curl -sf "$BASE/healthz" >/dev/null 2>&1 && break; sleep 0.5; done
mkdir "$W/proj"; cd "$W/proj"
cat > Cargo.toml <<EOF
[package]
name = "cargo-e2e"
version = "0.1.0"
edition = "2021"
[dependencies]
anyhow = "1"
[[bin]]
name = "cargo-e2e"
path = "src/main.rs"
EOF
mkdir src; echo 'fn main(){ let _: anyhow::Result<()> = Ok(()); }' > src/main.rs
#> the sparse replacement: point crates-io at this registry
mkdir -p "$W/cargo-home"
cat > "$W/cargo-home/config.toml" <<EOF
[source.crates-io]
replace-with = "easy"
[source.easy]
registry = "sparse+$BASE/artifacts/cargo/"
EOF
before=$(find "$DATA/blobs" -type f 2>/dev/null | wc -l)
CARGO_HOME="$W/cargo-home" timeout 120 cargo fetch 2>&1 | tail -3
after=$(find "$DATA/blobs" -type f 2>/dev/null | wc -l)
[ "$after" -gt "$before" ] && echo "cargo OK (cas $before->$after)" || { echo "cargo FAIL (cas $before->$after)"; exit 1; }
