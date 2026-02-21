# API Service (Flask)

Minimal API untuk lab operasi server RHEL-like.

## Endpoint
- `GET /health`
- `GET /health/db`

## Environment Variables
- `DB_HOST`
- `DB_PORT`
- `DB_NAME`
- `DB_USER`
- `DB_PASSWORD`
- `API_HOST` (default `0.0.0.0`)
- `API_PORT` (default `8080`)

## Build image lokal (opsional)
```bash
podman build -t localhost/redhatlab-api:0.1.0 .
```
