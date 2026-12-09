#!/usr/bin/env bash
# Build the e2e image from the built package and start the e2e stack
# (mealie + mock OIDC + ldap), matching .github/workflows/e2e.yml. Run as root.
# Expects the built package in ./dist at the repo root.
set -euo pipefail

echo "--- :docker: building image and starting e2e stack"
(
  cd tests/e2e/docker
  docker compose up -d --build --wait
)

echo "--- waiting for the mock OIDC server"
for _ in $(seq 1 60); do
  if curl -fsS http://localhost:8080/default/.well-known/openid-configuration >/dev/null 2>&1; then
    echo "mock OIDC server is up"
    exit 0
  fi
  sleep 1
done

echo "the mock OIDC server did not answer"
docker compose -f tests/e2e/docker/docker-compose.yml logs oidc-mock-server 2>&1 | tail -30 || true
exit 1
