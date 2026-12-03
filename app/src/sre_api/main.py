"""Production-hardened FastAPI microservice exposing health and Prometheus metrics."""

from __future__ import annotations

import json
import logging
import os
import socket
import time
from typing import Any

from fastapi import FastAPI, Request, Response
from fastapi.responses import JSONResponse
from prometheus_client import CONTENT_TYPE_LATEST, Counter, Histogram, generate_latest

logger = logging.getLogger("sre_api")
if not logger.handlers:
    handler = logging.StreamHandler()
    logger.addHandler(handler)
logger.setLevel(os.getenv("LOG_LEVEL", "INFO").upper())

# Prometheus counters and latency histograms exposed at /metrics for Managed Prometheus
REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests processed",
    ["method", "path", "status"],
)
REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency in seconds",
    ["method", "path"],
)


def create_app() -> FastAPI:
    """Application factory configured via environment variables."""
    app_version = os.getenv("APP_VERSION", "1.0.0")
    app_env = os.getenv("APP_ENV", "dev")
    ready_flag = os.getenv("APP_READY", "true").strip().lower() in {"1", "true", "yes"}

    application = FastAPI(title="SRE GKE API", version=app_version)
    application.state.ready = ready_flag

    # Record request latency, HTTP status counts, and single-line JSON logs (skipping /metrics scrapes)
    @application.middleware("http")
    async def telemetry_middleware(request: Request, call_next: Any) -> Response:
        start = time.perf_counter()
        response = await call_next(request)
        elapsed = time.perf_counter() - start
        path = request.url.path

        if path != "/metrics":
            REQUEST_COUNT.labels(request.method, path, str(response.status_code)).inc()
            REQUEST_LATENCY.labels(request.method, path).observe(elapsed)
            logger.info(
                json.dumps(
                    {
                        "method": request.method,
                        "path": path,
                        "status": response.status_code,
                        "duration_ms": round(elapsed * 1000, 2),
                        "env": app_env,
                        "version": app_version,
                    }
                )
            )
        return response

    @application.get("/")
    async def root() -> dict[str, str]:
        return {
            "service": "sre-api",
            "status": "ok",
            "version": app_version,
            "env": app_env,
            "pod": socket.gethostname(),
        }

    # Liveness probe endpoint: verifies the Python process and event loop are responsive
    @application.get("/healthz")
    async def healthz() -> dict[str, str]:
        return {"status": "alive"}

    # Readiness probe endpoint: returns 503 when APP_READY=false to pull pod from Service endpoints
    @application.get("/readyz")
    async def readyz() -> Response:
        if not application.state.ready:
            return JSONResponse(status_code=503, content={"status": "not_ready"})
        return JSONResponse(status_code=200, content={"status": "ready"})

    # Scrape endpoint consumed by GKE Managed Service for Prometheus (PodMonitoring)
    @application.get("/metrics")
    async def metrics() -> Response:
        return Response(content=generate_latest(), media_type=CONTENT_TYPE_LATEST)

    return application


app = create_app()
