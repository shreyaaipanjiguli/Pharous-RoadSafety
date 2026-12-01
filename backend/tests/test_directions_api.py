from backend.app.main import app
import backend.app.routers.routes as route_api


BENGALURU_PAYLOAD = {
    "origin": {"latitude": 12.9716, "longitude": 77.5946},
    "destination": {"latitude": 12.9352, "longitude": 77.6245},
}

MOCK_ROUTE = {
    "distance": 7503.0,
    "duration": 737.4,
    "geometry": {
        "type": "LineString",
        "coordinates": [
            [77.5946, 12.9716],
            [77.6100, 12.9500],
            [77.6245, 12.9352],
        ],
    },
}


def test_general_directions_work_outside_shiradi_corridor(monkeypatch, client):
    captured = {}

    async def mocked_get_route(origin, destination, alternatives=True):
        captured["origin"] = origin
        captured["destination"] = destination
        captured["alternatives"] = alternatives
        return {"routes": [MOCK_ROUTE]}

    monkeypatch.setattr(route_api, "get_route", mocked_get_route)

    response = client.post("/directions", json=BENGALURU_PAYLOAD)

    assert response.status_code == 200
    assert captured["origin"] == (77.5946, 12.9716)
    assert captured["destination"] == (77.6245, 12.9352)
    assert captured["alternatives"] is True

    body = response.json()
    assert len(body["routes"]) == 1

    route = body["routes"][0]
    assert route["distance_m"] == 7503.0
    assert route["duration_s"] == 737.4
    assert route["geometry"]["type"] == "LineString"
    assert route["geometry"]["coordinates"][0] == [77.5946, 12.9716]

    assert "risk_score" not in route
    assert "segments" not in route


def test_directions_returns_multiple_route_alternatives(monkeypatch, client):
    second_route = {
        **MOCK_ROUTE,
        "distance": 8694.7,
        "duration": 900.0,
    }

    async def mocked_get_route(*args, **kwargs):
        return {"routes": [MOCK_ROUTE, second_route]}

    monkeypatch.setattr(route_api, "get_route", mocked_get_route)

    response = client.post("/directions", json=BENGALURU_PAYLOAD)

    assert response.status_code == 200
    routes = response.json()["routes"]
    assert len(routes) == 2
    assert routes[0]["distance_m"] == 7503.0
    assert routes[1]["distance_m"] == 8694.7


def test_directions_osrm_timeout_returns_504(monkeypatch, client):
    async def timeout(*args, **kwargs):
        raise route_api.OSRMTimeoutError("OSRM routing request timed out.")

    monkeypatch.setattr(route_api, "get_route", timeout)

    response = client.post("/directions", json=BENGALURU_PAYLOAD)

    assert response.status_code == 504
    assert "timed out" in response.json()["detail"]


def test_directions_osrm_failure_returns_502(monkeypatch, client):
    async def failed_route(*args, **kwargs):
        raise route_api.OSRMError("No valid route was found.")

    monkeypatch.setattr(route_api, "get_route", failed_route)

    response = client.post("/directions", json=BENGALURU_PAYLOAD)

    assert response.status_code == 502
    assert "No valid route" in response.json()["detail"]


def test_directions_empty_route_collection_returns_502(monkeypatch, client):
    async def empty_route(*args, **kwargs):
        return {"routes": []}

    monkeypatch.setattr(route_api, "get_route", empty_route)

    response = client.post("/directions", json=BENGALURU_PAYLOAD)

    assert response.status_code == 502


def test_directions_invalid_coordinates_return_422(monkeypatch, client):
    called = False

    async def unexpected_route(*args, **kwargs):
        nonlocal called
        called = True
        raise AssertionError("OSRM must not be called for invalid coordinates.")

    monkeypatch.setattr(route_api, "get_route", unexpected_route)

    payload = {
        "origin": {"latitude": 91.0, "longitude": 77.5946},
        "destination": BENGALURU_PAYLOAD["destination"],
    }

    response = client.post("/directions", json=payload)

    assert response.status_code == 422
    assert called is False


def test_directions_malformed_osrm_data_returns_502(monkeypatch, client):
    async def malformed_route(*args, **kwargs):
        return {
            "routes": [{
                "distance": float("nan"),
                "duration": 100.0,
                "geometry": MOCK_ROUTE["geometry"],
            }]
        }

    monkeypatch.setattr(route_api, "get_route", malformed_route)

    response = client.post("/directions", json=BENGALURU_PAYLOAD)

    assert response.status_code == 502


def test_openapi_contains_general_directions_path():
    paths = app.openapi()["paths"]

    assert "/directions" in paths
    assert "post" in paths["/directions"]
