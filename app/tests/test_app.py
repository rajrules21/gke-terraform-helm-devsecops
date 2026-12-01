"""Unit tests for sre-api health, readiness, metadata, and Prometheus metrics."""

from __future__ import annotations

from fastapi.testclient import TestClient

from sre_api.main import create_app


def test_root_returns_service_metadata(monkeypatch) -> None:
    monkeypatch.setenv("APP_VERSION", "2.3.4")
    monkeypatch.setenv("APP_ENV", "staging")
    client = TestClient(create_app())

    resp = client.get("/")
    assert resp.status_code == 200
    body = resp.json()
    assert body["service"] == "sre-api"
    assert body["version"] == "2.3.4"
    assert body["env"] == "staging"


def test_healthz_and_readyz_endpoints(monkeypatch) -> None:
    monkeypatch.setenv("APP_READY", "true")
    client = TestClient(create_app())
    assert client.get("/healthz").status_code == 200
    assert client.get("/readyz").status_code == 200

    monkeypatch.setenv("APP_READY", "false")
    not_ready_client = TestClient(create_app())
    assert not_ready_client.get("/readyz").status_code == 503


def test_metrics_exposes_prometheus_counters() -> None:
    client = TestClient(create_app())
    client.get("/")
    metrics_resp = client.get("/metrics")

    assert metrics_resp.status_code == 200
    assert "http_requests_total" in metrics_resp.text
    assert "http_request_duration_seconds" in metrics_resp.text
