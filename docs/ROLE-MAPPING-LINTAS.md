# Mapping Lab ke Peran System Engineer / Hardware System Engineer

## 1. New Project Implementation
- Menyiapkan HLD/LLD.
- Menentukan arsitektur single-node sesuai batas resource.
- Implementasi baseline OS + service dengan Ansible.

## 2. Operation
- Menjalankan service melalui `systemd`.
- Monitoring health endpoint dan status container.
- Menangani operasi harian berbasis runbook.

## 3. Maintenance
- Patch OS menggunakan `dnf`.
- Prosedur pre/post maintenance check.
- Validasi layanan pasca perubahan.

## 4. Monitoring
- Health check shell-based (ringan, cepat, auditable).
- Observasi log melalui `journalctl` dan `podman logs`.
- Verifikasi resource: CPU, memory, disk, port, firewall.

## 5. Reporting
- Generate laporan bulanan health server.
- Ringkasan availability, incident, maintenance, rekomendasi risiko.

## 6. Dokumentasi (HLD/LLD)
- Menyediakan dokumen desain dari level konsep ke level implementasi.
- Menjadi acuan handover, audit internal, dan perbaikan berkelanjutan.

## 7. Troubleshooting
- SOP incident untuk API down, DB fail, firewall issue, disk tinggi, SELinux issue.
- Recovery step-by-step dan escalation path.
