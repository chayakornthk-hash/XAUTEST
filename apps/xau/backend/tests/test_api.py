"""API Tests"""
import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health_check():
    """Test health check endpoint"""
    response = client.get("/api/v1/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "healthy"
    assert "timestamp" in data


def test_root():
    """Test root endpoint"""
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert "XAU Gold Trading Analysis API" in data["message"]


def test_get_source_stats():
    """Test source stats endpoint"""
    response = client.get("/api/v1/stats/sources")
    assert response.status_code == 200
    data = response.json()
    assert "yahoo_finance" in data
    assert "alpha_vantage" in data
