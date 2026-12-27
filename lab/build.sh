#!/bin/bash
# Rebuilds the generator. Run after each Rust change.
cd "$(dirname "$0")/.."; for p in nn_packer blueprint; do cargo build -q --lib --release --target wasm32-unknown-unknown --manifest-path packages/$p/Cargo.toml || exit 1; done
