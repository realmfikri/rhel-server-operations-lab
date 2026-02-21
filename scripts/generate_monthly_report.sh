#!/usr/bin/env bash
set -euo pipefail

# WARNING: Script ini hanya untuk VM lab target.
NOW_UTC="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
MONTH="$(date +"%Y-%m")"
HOST="$(hostname -f 2>/dev/null || hostname)"
OUT_DIR="/opt/redhat-lab/reports"
OUT_FILE="${OUT_DIR}/monthly-health-report-${MONTH}.md"

mkdir -p "$OUT_DIR"

UPTIME="$(uptime -p || true)"
LOADAVG="$(awk '{print $1" "$2" "$3}' /proc/loadavg 2>/dev/null || echo 'n/a')"
MEM_SUMMARY="$(free -h | awk 'NR==2{print "used=" $3 ", total=" $2 ", available=" $7}')"
DISK_SUMMARY="$(df -h / | awk 'NR==2{print "used=" $3 ", total=" $2 ", usage=" $5}')"
SELINUX_MODE="$(getenforce 2>/dev/null || echo 'unknown')"
FW_PORTS="$(firewall-cmd --zone=public --list-ports 2>/dev/null || echo 'unknown')"

svc_line() {
  local svc="$1"
  if systemctl is-active --quiet "$svc"; then
    echo "${svc}: active"
  else
    echo "${svc}: inactive"
  fi
}

cat > "$OUT_FILE" <<REPORT
# Monthly Health Report - ${MONTH}

## Executive Summary
- Report generated at: ${NOW_UTC}
- Host: ${HOST}
- Overall status: $(svc_line redhatlab-postgres), $(svc_line redhatlab-api), $(svc_line redhatlab-nginx)
- Key note: Lab single-node dalam kondisi operasional normal jika semua service `active`.

## Server Inventory
- Node count: 1
- Hostname: ${HOST}
- OS family target: RHEL-like (Rocky/Alma Linux 9)
- Runtime: Podman + systemd

## Uptime / Availability Summary
- Uptime: ${UPTIME}
- Load average (1m/5m/15m): ${LOADAVG}

## Resource Usage Summary
- Memory: ${MEM_SUMMARY}
- Disk rootfs: ${DISK_SUMMARY}

## Service Health Summary
- $(svc_line redhatlab-postgres)
- $(svc_line redhatlab-api)
- $(svc_line redhatlab-nginx)
- SELinux mode: ${SELINUX_MODE}
- firewalld open ports (public): ${FW_PORTS}

## Incident Summary
- Tidak ada incident mayor tercatat pada periode ini. (placeholder)
- Jika ada incident, tambahkan timeline singkat + root cause + recovery.

## Maintenance Activities
- Placeholder: patch `dnf update`, restart service, validasi endpoint.

## Risks / Recommendations
- Gunakan tag image yang fixed untuk rollback lebih aman.
- Simpan output pre/post maintenance setiap perubahan besar.
- Review penggunaan disk `/opt/redhat-lab/postgres/data` secara berkala.
REPORT

echo "[INFO] Laporan dibuat: ${OUT_FILE}"
