#!/usr/bin/env bash
# Shared setup for Buildkite steps.
#
# The hosted agents run as root on Ubuntu 22.04 with no project toolchain
# preinstalled and an empty HOME, so every step installs the mise-managed
# toolchain pinned in mise.toml and puts it on PATH. Pass the tools to install
# as arguments, e.g.
#
#   source .buildkite/bootstrap.sh node pnpm
#
set -euo pipefail

export HOME="${HOME:-/root}"
export DEBIAN_FRONTEND=noninteractive
# Install from the committed lockfile; never re-resolve (matches mise.toml [env]).
export UV_FROZEN=1
# Keep mise non-interactive.
export MISE_YES=1
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

if ! command -v curl >/dev/null 2>&1; then
  apt-get update -qq && apt-get install -y -qq curl ca-certificates
fi

if ! command -v mise >/dev/null 2>&1; then
  echo "--- :arrow_down: installing mise"
  curl -fsSL https://mise.run | sh
fi

export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

echo "--- :package: installing pinned tools: $*"
mise install "$@"
eval "$(mise activate bash --shims)"
mise ls
