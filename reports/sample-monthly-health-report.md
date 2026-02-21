# Monthly Health Report - 2026-02

## Executive Summary
- Report generated at: 2026-02-21T08:00:00Z
- Host: rh-lab-01
- Overall status: redhatlab-postgres: active, redhatlab-api: active, redhatlab-nginx: active
- Key note: Lingkungan lab stabil untuk kebutuhan demo implementasi-operasi-maintenance.

## Server Inventory
- Node count: 1
- Hostname: rh-lab-01
- VM spec: 2 vCPU, 4 GB RAM, dynamic disk 40 GB
- OS: Rocky Linux 9

## Uptime / Availability Summary
- Uptime: up 12 days, 4 hours, 15 minutes
- Availability target lab: best effort non-production
- Availability observed (periode laporan): 99.2%

## Resource Usage Summary
- CPU load avg: 0.12 / 0.09 / 0.08
- Memory: used 1.2Gi, total 3.7Gi, available 2.2Gi
- Disk `/`: 38% used
- Disk `/opt/redhat-lab/postgres/data`: 1.1Gi used

## Service Health Summary
- redhatlab-postgres: active
- redhatlab-api: active
- redhatlab-nginx: active
- SELinux mode: Enforcing
- firewalld ports: 22/tcp 80/tcp 8080/tcp

## Incident Summary
- 2026-02-08: API sempat down setelah update image (durasi 7 menit).
- Root cause: environment variable DB password mismatch.
- Recovery: update env file via Ansible, restart `redhatlab-api`, validasi endpoint `/health/db`.

## Maintenance Activities
- 2026-02-07: patch OS (`dnf update -y`) + reboot terjadwal.
- 2026-02-14: cleanup image Podman tidak terpakai.
- 2026-02-20: verifikasi runbook dan smoke test pasca reboot.

## Risks / Recommendations
- Terapkan rotasi log container untuk mengontrol penggunaan disk.
- Pertimbangkan backup dump PostgreSQL mingguan untuk simulasi DR dasar.
- Pertahankan penggunaan image tag versioned agar rollback cepat.
