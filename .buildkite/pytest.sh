#!/usr/bin/env bash
# Run the backend pytest suite against one database engine. Runs as the
# non-root ci user (via as-ci.sh); the ldap/postgres services are already
# started by start-services.sh. Environment mirrors the "Pytest" step in
# .github/workflows/test-backend.yml.
set -euo pipefail

DB="${1:?usage: pytest.sh <sqlite|postgres>}"

echo "--- :package: syncing backend dependencies (${DB})"
if [ "$DB" = "postgres" ]; then
  uv sync --group dev --extra pgsql
else
  uv sync --group dev
fi

export DB_ENGINE="$DB"
export POSTGRES_SERVER=localhost
export POSTGRES_USER=mealie
export POSTGRES_PASSWORD=mealie
export POSTGRES_DB=mealie
export POSTGRES_PORT=5432

export LDAP_AUTH_ENABLED=True
export LDAP_SERVER_URL=ldap://localhost:10389
export LDAP_TLS_INSECURE=true
export LDAP_ENABLE_STARTTLS=false
export LDAP_BASE_DN="ou=people,dc=planetexpress,dc=com"
export LDAP_QUERY_BIND="cn=admin,dc=planetexpress,dc=com"
export LDAP_QUERY_PASSWORD="GoodNewsEveryone"
export LDAP_USER_FILTER="(&(|({id_attribute}={input})({mail_attribute}={input}))(|(memberOf=cn=ship_crew,ou=people,dc=planetexpress,dc=com)(memberOf=cn=admin_staff,ou=people,dc=planetexpress,dc=com)))"
export LDAP_ADMIN_FILTER="memberOf=cn=admin_staff,ou=people,dc=planetexpress,dc=com"
export LDAP_ID_ATTRIBUTE=uid
export LDAP_NAME_ATTRIBUTE=cn
export LDAP_MAIL_ATTRIBUTE=mail

echo "--- :pytest: running backend tests (${DB})"
mise run py:test
