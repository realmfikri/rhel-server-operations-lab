# RUNBOOK Operasional Harian

## 1. Start/Stop/Restart Service
```bash
sudo systemctl start redhatlab-postgres redhatlab-api redhatlab-nginx
sudo systemctl stop redhatlab-nginx redhatlab-api redhatlab-postgres
sudo systemctl restart redhatlab-postgres redhatlab-api redhatlab-nginx
sudo systemctl status redhatlab-postgres redhatlab-api redhatlab-nginx
```

## 2. Cek Log
- Log unit systemd:
```bash
sudo journalctl -u redhatlab-postgres -n 100 --no-pager
sudo journalctl -u redhatlab-api -n 100 --no-pager
sudo journalctl -u redhatlab-nginx -n 100 --no-pager
```
- Log container Podman:
```bash
sudo podman logs --tail 100 redhatlab-postgres
sudo podman logs --tail 100 redhatlab-api
sudo podman logs --tail 100 redhatlab-nginx
```

## 3. Verifikasi Firewall
```bash
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --zone=public --list-ports
sudo firewall-cmd --zone=public --list-services
```

## 4. Verifikasi SELinux
```bash
getenforce
sestatus
```
Jika ada error permission volume container, cek audit log:
```bash
sudo ausearch -m AVC -ts recent
```

## 5. Troubleshooting Dasar
- Cek container aktif:
```bash
sudo podman ps -a
```
- Cek port listen:
```bash
sudo ss -tulpen | egrep ':22|:80|:8080|:5432'
```
- Cek API:
```bash
curl -s http://localhost/health | jq .
curl -s http://localhost/health/db | jq .
```

## 6. Rollback Image Tag (Cepat)
1. Edit variable image tag di `group_vars/all.yml`.
2. Jalankan ulang playbook role terkait.
3. Restart service terkait dan validasi endpoint.

## 7. Reboot dan Verifikasi Pasca Reboot
```bash
sudo reboot
# login kembali
sudo systemctl is-active redhatlab-postgres redhatlab-api redhatlab-nginx
sudo podman ps
curl -s http://localhost/health
curl -s http://localhost/health/db
```
