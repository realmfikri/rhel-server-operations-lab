#!/usr/bin/env bash
set -euo pipefail

# WARNING: Script ini ditujukan untuk target VM Rocky/Alma lab, bukan host Ubuntu kerja.

TS="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
HOST="$(hostname -f 2>/dev/null || hostname)"

echo "=== REDHAT LAB HEALTH CHECK ==="
echo "timestamp_utc: ${TS}"
echo "hostname: ${HOST}"
echo

echo "[uptime]"
uptime
echo

echo "[load_average]"
cat /proc/loadavg
echo

echo "[cpu_summary]"
lscpu | egrep 'Model name|CPU\(s\)|Thread|Core|Socket' || true
echo

echo "[memory_usage]"
free -h
echo

echo "[disk_usage]"
df -h
echo

echo "[systemd_redhatlab_services]"
for svc in redhatlab-postgres redhatlab-api redhatlab-nginx; do
  if systemctl is-active --quiet "$svc"; then
    echo "$svc: active"
  else
    echo "$svc: inactive"
  fi
done
echo

echo "[podman_ps]"
podman ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' || true
echo

echo "[listening_ports]"
ss -tulpen || true
echo

echo "[firewalld]"
firewall-cmd --get-active-zones || true
firewall-cmd --zone=public --list-ports || true
echo

echo "[selinux]"
getenforce || true
sestatus || true
echo

echo "[recent_critical_logs]"
journalctl -p err -n 40 --no-pager || true
echo

echo "=== END HEALTH CHECK ==="
