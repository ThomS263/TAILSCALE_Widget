#!/usr/bin/env bash
set -euo pipefail

cmake -B build -S .
cmake --build build
cmake --install build --prefix "$HOME/.local"
echo "Installed Tailscale Monitor. Add it from the Plasma widget chooser."
