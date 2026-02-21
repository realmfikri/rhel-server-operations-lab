# SOP Incident Handling

## Incident 1: API Service Down
### Gejala
- `curl /health` gagal atau timeout.
- `systemctl status redhatlab-api` tidak `active`.
### Pengecekan
```bash
sudo systemctl status redhatlab-api
sudo journalctl -u redhatlab-api -n 100 --no-pager
sudo podman logs --tail 100 redhatlab-api
```
### Hint Root Cause
- Crash aplikasi, env var salah, image rusak, port bentrok.
### Langkah Recovery
1. Validasi file env API.
2. Pull/redeploy image versi stabil.
3. `sudo systemctl restart redhatlab-api`.
4. Uji `/health` dan `/health/db`.
### Escalation
- Jika gagal >15 menit, eskalasi ke lead engineer dengan log unit + container.

## Incident 2: DB Connection Failed
### Gejala
- Endpoint `/health/db` mengembalikan status gagal.
### Pengecekan
```bash
sudo systemctl status redhatlab-postgres
sudo podman logs --tail 100 redhatlab-postgres
sudo podman exec -it redhatlab-postgres pg_isready -U <db_user>
```
### Hint Root Cause
- Credential mismatch, service DB belum ready, volume permission.
### Langkah Recovery
1. Cocokkan env DB API dan PostgreSQL.
2. Restart postgres lalu API.
3. Uji kembali `/health/db`.
### Escalation
- Jika data issue terindikasi korup, hentikan write dan eskalasi.

## Incident 3: Port Blocked by Firewall
### Gejala
- Service aktif tapi tidak bisa diakses dari jaringan.
### Pengecekan
```bash
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --list-ports
sudo ss -tulpen | egrep ':80|:8080'
```
### Hint Root Cause
- Rule belum terpasang permanen/reload belum dilakukan.
### Langkah Recovery
```bash
sudo firewall-cmd --zone=public --add-port=80/tcp --permanent
sudo firewall-cmd --zone=public --add-port=8080/tcp --permanent
sudo firewall-cmd --reload
```
### Escalation
- Bila ada kebijakan network eksternal (bukan host firewall), koordinasi dengan tim network.

## Incident 4: Disk Usage High
### Gejala
- `df -h` menunjukkan partisi >85%.
### Pengecekan
```bash
df -h
sudo du -xhd1 /opt/redhat-lab | sort -h
sudo podman system df
```
### Hint Root Cause
- Log menumpuk, image/container dangling, data DB membesar.
### Langkah Recovery
1. Rotasi/bersihkan log non-kritis.
2. Cleanup image tak terpakai dengan hati-hati.
3. Evaluasi retensi data laporan/log.
### Escalation
- Jika pertumbuhan cepat berulang, butuh perencanaan kapasitas.

## Incident 5: SELinux Volume Permission Issue
### Gejala
- Container gagal akses file/volume, ada `permission denied`.
### Pengecekan
```bash
getenforce
sudo ausearch -m AVC -ts recent
sudo journalctl -xe --no-pager | tail -n 100
```
### Hint Root Cause
- Volume bind mount tanpa label `:Z`/`:z`.
### Langkah Recovery
1. Perbaiki opsi volume pada command/unit container (`:Z`).
2. Redeploy unit via Ansible.
3. Restart service dan verifikasi.
### Escalation
- Jika perlu exception policy SELinux khusus, koordinasi dengan engineer security.
