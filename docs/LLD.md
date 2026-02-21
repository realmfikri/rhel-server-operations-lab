# Low-Level Design (LLD) - Red Hat-Style Server Operations Lab

## 1. Hostname Plan
- `rh-lab-01` : VM utama Rocky/Alma Linux 9 (single node)

## 2. IP Plan (Contoh Placeholder)
- Network mode: NAT (direkomendasikan)
- VM IP example: `192.168.122.50/24`
- Gateway example: `192.168.122.1`
- DNS example: `8.8.8.8`

## 3. Port Matrix
| Service | Container | Internal | Exposed Host | Keterangan |
|---|---|---:|---:|---|
| SSH | host | - | 22/tcp | akses admin |
| Nginx | redhatlab-nginx | 80 | 80/tcp | reverse proxy API |
| API | redhatlab-api | 8080 | 8080/tcp (opsional) | test direct API |
| PostgreSQL | redhatlab-postgres | 5432 | tidak dibuka | internal-only |

## 4. Firewall Matrix (firewalld)
- **Allow:** `22/tcp`, `80/tcp`, `8080/tcp`
- **Block by default:** `5432/tcp`
- Zone default: `public`

## 5. Service List + Nama Unit systemd
- `redhatlab-postgres.service`
- `redhatlab-api.service`
- `redhatlab-nginx.service`
- `firewalld.service`
- `chronyd.service`

## 6. Directory Structure pada VM
- Base dir: `/opt/redhat-lab`
- `/opt/redhat-lab/postgres/data` : persistent data PostgreSQL
- `/opt/redhat-lab/postgres/env` : file env PostgreSQL
- `/opt/redhat-lab/api/env` : file env API
- `/opt/redhat-lab/nginx/conf` : file konfigurasi Nginx
- `/opt/redhat-lab/scripts` : script operasional
- `/opt/redhat-lab/reports` : output laporan

## 7. Deployment Sequence
1. Provision VM Rocky/Alma 9 + akses SSH dari host Ubuntu.
2. Jalankan Ansible role `base` (paket, timezone, chrony, firewalld, user ops, SSH hardening opsional).
3. Jalankan role `podman` (persiapan runtime dan directory layout).
4. Jalankan role `postgres` (container + unit systemd).
5. Jalankan role `api` (container + unit systemd).
6. Jalankan role `reverse_proxy` (container + unit systemd + proxy config).
7. Jalankan role `monitoring` dan `reporting` (deploy script).
8. Validasi dengan smoke test dan health check.

## 8. Validation Checklist
- `systemctl is-active` semua service `redhatlab-*` bernilai `active`.
- `podman ps` menampilkan 3 container berjalan.
- `curl http://<vm-ip>/health` berhasil.
- `curl http://<vm-ip>/health/db` status DB `ok`.
- `firewall-cmd --list-ports` hanya port yang diizinkan.
- `getenforce` terverifikasi (Enforcing/Permissive sesuai kebijakan lab).

## 9. Catatan Backup/Restore (Basic)
- Backup cepat data DB: `podman exec redhatlab-postgres pg_dump ...` ke file timestamped.
- Backup config: simpan `/opt/redhat-lab/*/env` dan `nginx/conf`.
- Restore: deploy ulang image/container melalui Ansible + restore dump DB.
- Untuk lab disposable, mekanisme utama recovery adalah snapshot VM + rerun Ansible.
