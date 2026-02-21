# Catatan Host Ubuntu (Control Node)

## 1. Apa yang Tetap di Ubuntu Host
- Source code proyek `cobain_redhat`.
- Ansible control node (inventory, playbook, role).
- SSH key untuk akses ke VM target.

## 2. Apa yang Berjalan di VM Rocky/Alma
- Semua service lab: PostgreSQL, API, Nginx (via Podman + systemd).
- firewalld, SELinux policy enforcement, script operasional.

## 3. Kenapa VM Lebih Aman untuk Belajar RHEL-like
- Isolasi penuh dari host kerja.
- Risiko kesalahan konfigurasi tidak langsung impact OS Ubuntu kantor.
- Mudah reset/revert dengan snapshot.

## 4. Rekomendasi Safe VM Settings
- Network: NAT.
- Shared folders: nonaktifkan secara default.
- Disk: dynamic allocation.
- RAM: 2-4 GB cukup untuk lab ini.
- vCPU: 2 core minimum.
- Snapshot: ambil sebelum maintenance besar.

## 5. Cara Menghindari Dampak ke File Kerja
- Jalankan semua command deployment mengarah ke VM, bukan localhost.
- Verifikasi inventory Ansible sebelum execute.
- Hindari mounting direktori sensitif host ke VM/container.
- Simpan artefak report di dalam proyek ini atau di VM.
