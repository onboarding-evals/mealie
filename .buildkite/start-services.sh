#!/usr/bin/env bash
# Start the service containers the backend test suite needs, matching the
# `services:` block in .github/workflows/test-backend.yml. Run as root (needs
# docker). Ports are published to localhost, which the tests connect to.
set -euo pipefail

DB="${1:-sqlite}"

echo "--- :docker: starting LDAP test service"
docker rm -f mealie-ldap >/dev/null 2>&1 || true
docker run -d --name mealie-ldap -p 10389:10389 -p 10636:10636 rroemhild/test-openldap >/dev/null

if [ "$DB" = "postgres" ]; then
  echo "--- :docker: starting Postgres test service"
  docker rm -f mealie-postgres >/dev/null 2>&1 || true
  docker run -d --name mealie-postgres \
    -e POSTGRES_USER=mealie -e POSTGRES_PASSWORD=mealie -e POSTGRES_DB=mealie \
    -p 5432:5432 postgres >/dev/null
fi

wait_port() {
  local name="$1" port="$2" i
  echo "waiting for ${name} on 127.0.0.1:${port} ..."
  for i in $(seq 1 90); do
    if (exec 3<>"/dev/tcp/127.0.0.1/${port}") 2>/dev/null; then
      exec 3>&- 3<&- || true
      echo "${name} is up"
      return 0
    fi
    sleep 2
  done
  echo "timed out waiting for ${name}"
  docker logs "${name}" 2>&1 | tail -30 || true
  return 1
}

wait_port mealie-ldap 10389
if [ "$DB" = "postgres" ]; then
  wait_port mealie-postgres 5432
fi
