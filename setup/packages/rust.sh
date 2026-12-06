#!/usr/bin/env bash

# Fail (so install.sh's `critical` aborts) if rustup or the component install fails.
set -eo pipefail

# Match CARGO_HOME in config/.config/shell/sh/002-config-paths.sh; the shell config
# already puts $CARGO_HOME/bin on PATH, so rustup must not edit shell rc files.
export CARGO_HOME="${CARGO_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/cargo}"
export PATH="$CARGO_HOME/bin:$PATH"

if test ! "$(command -v cargo)"; then
	echo "rust not installed, installing rust;"
	curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi

if command -v rustup >/dev/null 2>&1; then
	rustup component add rust-analyzer
fi

echo "Rust 🦀 installed"
