# Red Hat-Style Server Operations Lab (Single-VM)

Project ini adalah portfolio/lab ringan untuk menunjukkan praktik operasional server enterprise Linux ala RHEL-like (Rocky Linux 9 / AlmaLinux 9) dengan pendekatan implementasi + operasi + maintenance + reporting + automation.

## Kenapa Ini "Red Hat-style"
Lab ini secara eksplisit menonjolkan komponen operasional yang umum di lingkungan enterprise RHEL-like:
- Package management dengan `dnf`
- Service management dengan `systemd`
- Firewall policy dengan `firewalld`
- SELinux awareness + troubleshooting dasar
- Runtime container `Podman` (bukan Docker)
- Deployment repeatable via Ansible roles/playbook
- Runbook + SOP maintenance + SOP incident + monthly report

## Arsitektur Singkat
- **Control Node (Ubuntu host):** hanya untuk Ansible + source code project.
- **Target Node (1 VM Rocky/Alma 9):** menjalankan seluruh service lab.
- Service pada VM:
  - PostgreSQL (Podman + systemd)
  - API Flask (Podman + systemd)
  - Nginx reverse proxy (Podman + systemd)

## Struktur Proyek
- `docs/` : HLD, LLD, runbook, SOP, host notes, role mapping.
- `ansible/` : inventory, playbook, vars, roles modular.
- `app/api/` : source API sederhana + Dockerfile.
- `deploy/` : contoh env, nginx conf, template systemd.
- `scripts/` : health check, smoke test, maintenance checks, report generator.
- `reports/` : contoh laporan bulanan.

## Batas Ubuntu Host vs VM
### Ubuntu host (aman untuk mesin kerja)
- Menyimpan repo ini.
- Menjalankan Ansible ke VM melalui SSH.
- Tidak ada perubahan firewall/network host Ubuntu dari project ini.

### Rocky/Alma VM
- Menerima semua konfigurasi Ansible.
- Menjalankan Podman containers, systemd units, firewalld rules, dan script operasional.

## Quickstart
1. Siapkan 1 VM Rocky/Alma Linux 9 (disarankan NAT network, tanpa shared folder).
2. Pastikan SSH dari Ubuntu host ke VM berjalan.
3. Sesuaikan inventory:
```bash
cd ansible
vi inventory.ini
```
4. Sesuaikan variabel:
```bash
vi group_vars/all.yml
```
5. Build image API (opsi A: build lokal di VM lalu push/pull sesuai kebutuhan; opsi B: gunakan registry image Anda).
6. Jalankan deployment dari Ubuntu host:
```bash
ansible-galaxy collection install ansible.posix community.general containers.podman
ansible-playbook site.yml -K
```
7. Validasi di VM:
```bash
sudo /opt/redhat-lab/scripts/health_check.sh
sudo /opt/redhat-lab/scripts/smoke_test.sh http://localhost
curl -s http://localhost/health | jq .
curl -s http://localhost/health/db | jq .
```
8. Generate report bulanan:
```bash
sudo /opt/redhat-lab/scripts/generate_monthly_report.sh
```

## Catatan TLS (Opsional)
Default lab menggunakan HTTP port 80 agar demo sederhana. Untuk eksperimen TLS self-signed:
- Tambahkan sertifikat self-signed ke mount config Nginx.
- Ubah `default.conf` agar listen `443 ssl`.
- Buka port `443/tcp` di firewalld.

## Safety Notes untuk Mesin Kerja
- Semua script `scripts/*.sh` diasumsikan dijalankan di VM target, bukan Ubuntu host.
- Hindari menggunakan inventory yang mengarah ke `localhost`.
- Tidak ada command destructive disk/partition di project ini.
- Resource footprint tetap ringan: single VM, tanpa stack monitoring berat.

## Cara Hapus Lab dengan Aman
1. Di VM target, stop dan disable service:
```bash
sudo systemctl disable --now redhatlab-nginx redhatlab-api redhatlab-postgres
```
2. Hapus container (jika masih ada):
```bash
sudo podman rm -f redhatlab-nginx redhatlab-api redhatlab-postgres || true
```
3. Hapus direktori lab di VM:
```bash
sudo rm -rf /opt/redhat-lab
sudo rm -f /etc/systemd/system/redhatlab-*.service
sudo systemctl daemon-reload
```
4. Hapus VM dari hypervisor.
5. Hapus folder project ini jika tidak diperlukan lagi.

## Acceptance Checklist
- [ ] VM Rocky/Alma 9 siap dan dapat di-SSH dari Ubuntu host.
- [ ] `ansible-playbook site.yml` selesai tanpa error.
- [ ] `dnf`, `systemd`, `firewalld`, SELinux, Podman terkonfigurasi di VM.
- [ ] Service `redhatlab-postgres`, `redhatlab-api`, `redhatlab-nginx` aktif.
- [ ] Endpoint `/health` dan `/health/db` sukses.
- [ ] Port firewall sesuai desain (`22`, `80`, `8080` opsional; `5432` tertutup eksternal).
- [ ] `health_check.sh` dan `smoke_test.sh` berjalan sukses.
- [ ] `generate_monthly_report.sh` menghasilkan report markdown.
- [ ] Dokumen HLD/LLD/RUNBOOK/SOP tersedia dan relevan.

## Manual Setup vs Automated Operations
### Manual setup
- Cepat untuk eksperimen awal, tapi rentan drift konfigurasi dan sulit diulang konsisten.

### Automated operations (Ansible)
- Repeatable, terukur, mudah audit, dan lebih cocok untuk workflow engineer di lingkungan integrator/enterprise.
- Mempermudah rollback via versioned vars dan redeploy role.
