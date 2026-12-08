#!/usr/bin/env bash
# Source this script from a pipeline step to install the mise toolchain.
# Pass the tools to install as arguments, for example: source .buildkite/setup.sh python uv
# It installs mise, puts the pinned tool versions from mise.toml on PATH, and
# exports the mise [env] variables (UV_FROZEN and the rest).
set -euo pipefail

if ! command -v mise >/dev/null 2>&1; then
  curl -fsSL https://mise.run | MISE_QUIET=1 sh
fi

export PATH="$HOME/.local/bin:$PATH"
export MISE_YES=1
# mise run installs missing tools on its own; keep it to the ones a step asks for.
export MISE_TASK_RUN_AUTO_INSTALL=false

mise install "$@"
eval "$(mise activate bash --shims)"
