from fastapi.testclient import TestClient
from unittest.mock import patch
from app import app

client = TestClient(app)


def test_health():
    response = client.get("/health")
    assert response.status_code == 200


def test_readiness():
    with patch("app.r.ping", return_value=True):
        response = client.get("/ready")
        assert response.status_code == 200


def test_store_value():
    with patch("app.r.set", return_value=True):
        response = client.post(
            "/cache",
            params={"key": "test", "value": "hello"}
        )
        assert response.status_code == 200


def test_get_value():
    with patch("app.r.get", return_value=b"hello"):
        response = client.get(
            "/cache",
            params={"key": "test"}
        )
        assert response.status_code == 200
        assert response.json()["value"] == "hello"


def test_missing_key():
    with patch("app.r.get", return_value=None):
        response = client.get(
            "/cache",
            params={"key": "missing"}
        )
        assert response.status_code == 404