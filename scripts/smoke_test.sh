#!/usr/bin/env bash
set -euo pipefail

# WARNING: Jalankan di VM target setelah deployment selesai.

BASE_URL="${1:-http://localhost}"

fail() {
  echo "[FAIL] $1" >&2
  exit 1
}

echo "[INFO] Smoke test base URL: ${BASE_URL}"

for svc in redhatlab-postgres redhatlab-api redhatlab-nginx; do
  systemctl is-active --quiet "$svc" || fail "service ${svc} tidak active"
  echo "[PASS] ${svc} active"
done

curl -fsS "${BASE_URL}/" >/dev/null || fail "GET / gagal"
echo "[PASS] GET /"

curl -fsS "${BASE_URL}/health" | jq . >/dev/null || fail "GET /health gagal"
echo "[PASS] GET /health"

HTTP_CODE="$(curl -s -o /tmp/redhatlab-healthdb.out -w "%{http_code}" "${BASE_URL}/health/db")"
if [[ "$HTTP_CODE" != "200" ]]; then
  cat /tmp/redhatlab-healthdb.out
  fail "GET /health/db gagal (HTTP ${HTTP_CODE})"
fi
jq . /tmp/redhatlab-healthdb.out >/dev/null || fail "response /health/db bukan JSON valid"
echo "[PASS] GET /health/db"

echo "[INFO] smoke test selesai"
