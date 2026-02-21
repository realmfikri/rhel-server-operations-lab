#!/usr/bin/env bash
set -euo pipefail

# WARNING: Script ini hanya untuk VM lab target.
OUT_DIR="/opt/redhat-lab/reports"
TS="$(date +"%Y%m%d-%H%M%S")"
OUT_FILE="${OUT_DIR}/pre-maintenance-${TS}.txt"

mkdir -p "$OUT_DIR"

echo "[INFO] Menjalankan pre-maintenance check -> ${OUT_FILE}"
/opt/redhat-lab/scripts/health_check.sh | tee "$OUT_FILE"

echo "[INFO] Pre-maintenance selesai"
