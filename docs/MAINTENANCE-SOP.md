# SOP Maintenance Server Lab

## 1. Pre-Maintenance Checklist
- Konfirmasi jadwal maintenance window.
- Jalankan pre-check:
```bash
sudo /opt/redhat-lab/scripts/pre_maintenance_check.sh
```
- Ambil backup minimum (env + config + dump DB jika perlu).
- Pastikan snapshot VM tersedia (opsional tapi direkomendasikan).
- Pastikan akses SSH fallback tersedia.

## 2. Prosedur Maintenance Window
1. Informasikan status maintenance (jika dipakai demo tim).
2. Stop service non-kritis jika diperlukan.
3. Jalankan update OS:
```bash
sudo dnf check-update
sudo dnf update -y
```
4. Jika ada update image container, ubah tag image pada Ansible vars.
5. Jalankan Ansible deployment ulang (idempotent).
6. Restart service aplikasi.

## 3. Alur Update/Patch
- Gunakan `dnf` untuk paket host.
- Gunakan image tag versioned (hindari `latest` untuk kontrol).
- Lakukan validasi endpoint setelah setiap perubahan utama.

## 4. Validasi Pasca Maintenance
```bash
sudo /opt/redhat-lab/scripts/post_maintenance_check.sh
sudo /opt/redhat-lab/scripts/smoke_test.sh
```
Checklist:
- service `active`
- container `running`
- endpoint API sukses
- firewalld rule sesuai
- SELinux mode tervalidasi

## 5. Rollback Notes
- Rollback cepat: kembalikan image tag sebelumnya lalu redeploy role terkait.
- Jika gagal total: revert snapshot VM dan jalankan verifikasi dasar.

## 6. Dokumentasi dan Reporting
- Catat aktivitas maintenance: tanggal, perubahan, hasil validasi, issue.
- Tambahkan ringkasan ke laporan bulanan.
