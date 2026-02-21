# High-Level Design (HLD) - Red Hat-Style Server Operations Lab

## 1. Latar Belakang
Lab ini dibuat untuk mensimulasikan pola kerja operasional server enterprise berbasis Linux RHEL-like (Rocky Linux 9/AlmaLinux 9) dalam skala kecil, aman, dan disposable. Fokus utamanya adalah implementasi server, operasi harian, monitoring, maintenance, reporting, serta otomasi menggunakan Ansible dari host Ubuntu.

## 2. Tujuan Sistem
- Menyediakan lab satu VM yang merepresentasikan praktik umum System Engineer di lingkungan system integrator.
- Menunjukkan penggunaan komponen inti RHEL-like: `dnf`, `systemd`, `firewalld`, SELinux, dan Podman.
- Menyediakan baseline dokumentasi operasional: runbook, SOP maintenance, SOP incident, dan laporan bulanan.

## 3. Ruang Lingkup
- Satu VM Rocky/Alma Linux 9 sebagai target node.
- Service dalam VM:
  - PostgreSQL (container Podman)
  - API sederhana (container Podman)
  - Nginx reverse proxy (container Podman)
- Manajemen deployment dan konfigurasi menggunakan Ansible dari host Ubuntu.
- Monitoring ringan berbasis shell script (tanpa stack monitoring berat).

## 4. Arsitektur High-Level
- Ubuntu host: control node Ansible + source code proyek.
- Rocky/Alma VM: seluruh workload server lab.
- Port publik VM: `22/tcp`, `80/tcp`, `8080/tcp` (opsional validasi direct API).
- Port database `5432/tcp` tidak dibuka eksternal secara default.

## 5. Komponen Utama
- **Automation:** Ansible playbook + role modular (`base`, `podman`, `postgres`, `api`, `reverse_proxy`, `monitoring`, `reporting`).
- **Container Runtime:** Podman dengan persistent volume di `/opt/redhat-lab`.
- **Service Manager:** unit `systemd` untuk lifecycle container.
- **Network Security:** firewalld untuk kontrol port.
- **Security Context:** SELinux awareness dan troubleshooting volume label untuk container.
- **Operational Script:** health check, smoke test, pre/post maintenance, monthly report.

## 6. Topologi Jaringan (Sederhana)
```text
+---------------------------+            +--------------------------------+
| Ubuntu Host (Control)     |  SSH:22    | Rocky/Alma VM (Single Node)    |
| - Ansible                 +----------->| - Podman containers            |
| - Project files           |            |   - postgres                   |
+---------------------------+            |   - api                        |
                                         |   - nginx reverse proxy        |
                                         | - firewalld + systemd + SELinux|
                                         +--------------------------------+
```

## 7. Asumsi dan Batasan
- Lab disposable dan non-production.
- Tidak menggunakan multi-node cluster atau Kubernetes/OpenShift.
- Tidak ada perubahan destructive pada host Ubuntu.
- Kinerja disesuaikan untuk resource VM yang terbatas.

## 8. Risiko dan Mitigasi
- **Risiko:** SELinux menghambat akses volume container.
  - **Mitigasi:** gunakan label volume `:Z`/`:z`, cek audit log, dokumentasi troubleshooting.
- **Risiko:** Port service tidak bisa diakses.
  - **Mitigasi:** validasi firewalld zone/rules dan binding port container.
- **Risiko:** Drift konfigurasi manual.
  - **Mitigasi:** jalankan ulang Ansible secara idempotent.
- **Risiko:** Gangguan saat update paket.
  - **Mitigasi:** pre-check, snapshot VM, prosedur rollback image tag.
