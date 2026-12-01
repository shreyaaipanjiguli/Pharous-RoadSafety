from backend.app.routers import safe_places as safe_places_api


def test_nearby_endpoint_returns_places(monkeypatch, client):
    async def fake_get_nearby_places(**kwargs):
        assert kwargs["latitude"] == 12.85
        assert kwargs["longitude"] == 75.60
        assert kwargs["radius_m"] == 3000
        assert kwargs["categories"] == ["hospital", "police"]

        return {
            "places": [
                {
                    "id": "node/1",
                    "name": "Test Hospital",
                    "category": "hospital",
                    "latitude": 12.85,
                    "longitude": 75.60,
                    "address": None,
                    "distance_m": 0,
                }
            ],
            "radius_m": 3000,
            "count": 1,
            "source": "OpenStreetMap",
        }

    monkeypatch.setattr(
        safe_places_api,
        "get_nearby_places",
        fake_get_nearby_places,
    )

    response = client.get(
        "/safe-places/nearby",
        params={
            "latitude": 12.85,
            "longitude": 75.60,
            "radius_m": 3000,
            "categories": "hospital,police",
        },
    )

    assert response.status_code == 200
    assert response.json()["count"] == 1
    assert response.json()["places"][0]["name"] == "Test Hospital"


def test_invalid_category_is_rejected(client):
    response = client.get(
        "/safe-places/nearby",
        params={
            "latitude": 12.85,
            "longitude": 75.60,
            "categories": "hospital,unknown",
        },
    )

    assert response.status_code == 422


def test_invalid_coordinates_are_rejected(client):
    response = client.get(
        "/safe-places/nearby",
        params={
            "latitude": 95,
            "longitude": 75.60,
        },
    )

    assert response.status_code == 422


def test_upstream_failure_returns_bad_gateway(monkeypatch, client):
    async def failed_request(**kwargs):
        raise safe_places_api.SafePlacesError("Overpass unavailable")

    monkeypatch.setattr(
        safe_places_api,
        "get_nearby_places",
        failed_request,
    )

    response = client.get(
        "/safe-places/nearby",
        params={
            "latitude": 12.85,
            "longitude": 75.60,
            "categories": "hospital",
        },
    )

    assert response.status_code == 502
