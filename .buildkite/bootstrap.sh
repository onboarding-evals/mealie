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
# The toolchain and the pnpm store are installed to shared, world-readable
# locations so steps that drop to a non-root user (backend tests, e2e) can use
# the same install - see .buildkite/as-ci.sh.
set -euo pipefail

export HOME="${HOME:-/root}"
export DEBIAN_FRONTEND=noninteractive
# Install from the committed lockfile; never re-resolve (matches mise.toml [env]).
export UV_FROZEN=1
export MISE_YES=1
export MISE_DATA_DIR="${MISE_DATA_DIR:-/opt/mise/data}"
export MISE_INSTALL_PATH="${MISE_INSTALL_PATH:-/usr/local/bin/mise}"
# World-readable pnpm store so a non-root user can resolve node_modules symlinks.
export npm_config_store_dir="${npm_config_store_dir:-/opt/pnpm/store}"
export PATH="/usr/local/bin:$MISE_DATA_DIR/shims:$PATH"

mkdir -p /opt/mise /opt/pnpm

if ! command -v curl >/dev/null 2>&1; then
  apt-get update -qq && apt-get install -y -qq curl ca-certificates
fi

if ! command -v mise >/dev/null 2>&1; then
  echo "--- :arrow_down: installing mise"
  curl -fsSL https://mise.run | MISE_INSTALL_PATH="$MISE_INSTALL_PATH" sh
fi

export PATH="/usr/local/bin:$MISE_DATA_DIR/shims:$PATH"

echo "--- :package: installing pinned tools: $*"
mise install "$@"
eval "$(mise activate bash --shims)"

# Let non-root steps read the shared toolchain and pnpm store.
chmod -R a+rX /opt/mise /opt/pnpm 2>/dev/null || true

mise ls
