#!/usr/bin/env bash
# System libraries the backend needs to build its Python dependencies.
# python-ldap compiles against the SASL/LDAP/SSL headers, matching the
# "Install dependencies" step in .github/workflows/test-backend.yml.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
echo "--- :ubuntu: installing backend system libraries"
apt-get update -qq
apt-get install -y -qq build-essential libsasl2-dev libldap2-dev libssl-dev
