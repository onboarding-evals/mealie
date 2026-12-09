#!/usr/bin/env bash
# Run the Playwright e2e tests as the non-root ci user (Chromium refuses to run
# as root). Browsers are installed to a shared path by the e2e step.
set -euo pipefail

export PLAYWRIGHT_BROWSERS_PATH=/opt/pw
export PLAYWRIGHT_HTML_OPEN=never

cd tests/e2e
echo "--- :playwright: running e2e tests"
pnpm playwright test
