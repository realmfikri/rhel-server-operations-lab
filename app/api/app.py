"""Minimal API for Red Hat-style lab.

Endpoints:
- GET /health
- GET /health/db
"""

import os
from datetime import datetime, timezone

from flask import Flask, jsonify
import psycopg2

app = Flask(__name__)


def get_db_conn():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "127.0.0.1"),
        port=int(os.getenv("DB_PORT", "5432")),
        dbname=os.getenv("DB_NAME", "redhatlab"),
        user=os.getenv("DB_USER", "redhatlab"),
        password=os.getenv("DB_PASSWORD", "redhatlab"),
        connect_timeout=3,
    )


@app.get("/health")
def health():
    return jsonify(
        {
            "status": "ok",
            "service": "redhatlab-api",
            "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        }
    )


@app.get("/health/db")
def health_db():
    try:
        with get_db_conn() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
                _ = cur.fetchone()
        return jsonify({"status": "ok", "database": "reachable"}), 200
    except Exception as exc:
        return (
            jsonify(
                {
                    "status": "degraded",
                    "database": "unreachable",
                    "error": str(exc),
                }
            ),
            503,
        )


if __name__ == "__main__":
    listen_host = os.getenv("API_HOST", "0.0.0.0")
    listen_port = int(os.getenv("API_PORT", "8080"))
    app.run(host=listen_host, port=listen_port)
