#!/usr/bin/env bash
# Build the frontend and the Python wheel into ./dist at the repo root, matching
# .github/workflows/build-package.yml. The container image build consumes this
# via `docker build --build-context packages=dist`. Run as root.
#
# Needs node, pnpm, python and uv on PATH (source .buildkite/bootstrap.sh first).
set -euo pipefail

echo "--- :nuxt: building frontend"
(
  cd frontend
  pnpm install --prefer-offline
  pnpm generate
)

rm -rf mealie/frontend
cp -a frontend/dist mealie/frontend
echo '__version__ = "ci"' > mealie/__init__.py

echo "--- :package: building wheel and requirements"
SKIP_PACKAGE_DEPS=true mise run py:package

ls -la dist
