from app.web import app

client = app.test_client()


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json() == {"status": "ok"}


def test_add_endpoint():
    response = client.get("/add?a=2&b=3")
    assert response.get_json() == {"result": 5.0}


def test_divide_by_zero_returns_400():
    response = client.get("/divide?a=1&b=0")
    assert response.status_code == 400
