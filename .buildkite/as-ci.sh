#!/usr/bin/env bash
# Run "$@" as the non-root "ci" user, reusing the root-installed shared
# toolchain. Used for the backend test suite (so root does not bypass
# permission checks) and the e2e browsers (Chromium refuses to run as root).
set -euo pipefail

id ci >/dev/null 2>&1 || useradd -m -s /bin/bash ci

# The checkout and anything written into it (uv's .venv, node_modules, test
# artifacts) must be writable by the ci user.
chown -R ci:ci .

exec sudo -u ci -H env \
  HOME=/home/ci \
  PATH="/usr/local/bin:/opt/mise/data/shims:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin" \
  MISE_DATA_DIR=/opt/mise/data \
  MISE_YES=1 \
  MISE_TASK_RUN_AUTO_INSTALL=false \
  UV_FROZEN=1 \
  npm_config_store_dir=/opt/pnpm/store \
  "$@"
