#!/usr/bin/env bash
# Run the Playwright e2e tests as the non-root ci user (Chromium refuses to run
# as root). Browsers are installed to a shared path by the e2e step.
set -euo pipefail

export PLAYWRIGHT_BROWSERS_PATH=/opt/pw
export PLAYWRIGHT_HTML_OPEN=never
# The project's playwright.config.ts enables retries (2) and a single worker
# only when CI is set - the same behaviour it relies on in GitHub Actions. The
# non-root wrapper (as-ci.sh) uses an env allowlist that drops CI, so set it
# here, otherwise flaky UI timing (e.g. ldap login) fails with 0 retries.
export CI=true

cd tests/e2e
echo "--- :playwright: running e2e tests"
pnpm playwright test
