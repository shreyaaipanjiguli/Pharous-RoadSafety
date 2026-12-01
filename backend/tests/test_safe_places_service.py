import asyncio
from unittest.mock import AsyncMock, MagicMock, patch

import httpx
import pytest

from backend.app.services.safe_places_service import (
    SafePlacesError,
    _distance_m,
    _normalize_element,
    get_nearby_places,
)


def test_distance_is_zero_for_same_coordinates():
    assert _distance_m(12.85, 75.60, 12.85, 75.60) == 0


def test_normalizes_hospital_node():
    place = _normalize_element(
        {
            "type": "node",
            "id": 123,
            "lat": 12.85,
            "lon": 75.60,
            "tags": {
                "amenity": "hospital",
                "name": "Test Hospital",
                "addr:city": "Bengaluru",
            },
        },
        12.85,
        75.60,
    )

    assert place["id"] == "node/123"
    assert place["name"] == "Test Hospital"
    assert place["category"] == "hospital"
    assert place["address"] == "Bengaluru"
    assert place["distance_m"] == 0


def test_normalizes_way_using_center_coordinates():
    place = _normalize_element(
        {
            "type": "way",
            "id": 456,
            "center": {"lat": 12.86, "lon": 75.61},
            "tags": {"amenity": "pharmacy"},
        },
        12.85,
        75.60,
    )

    assert place is not None
    assert place["category"] == "pharmacy"
    assert place["latitude"] == 12.86


def test_ignores_malformed_elements():
    assert _normalize_element({}, 12.85, 75.60) is None
    assert _normalize_element(
        {
            "type": "way",
            "id": 10,
            "center": None,
            "tags": {"amenity": "hospital"},
        },
        12.85,
        75.60,
    ) is None


def _run_with_payload(payload):
    response = MagicMock()
    response.raise_for_status.return_value = None
    response.json.return_value = payload

    client = AsyncMock()
    client.post.return_value = response

    with patch(
        "backend.app.services.safe_places_service.httpx.AsyncClient"
    ) as client_class:
        client_class.return_value.__aenter__.return_value = client

        result = asyncio.run(
            get_nearby_places(
                12.85,
                75.60,
                radius_m=5000,
                categories=["hospital", "pharmacy"],
            )
        )

    return result, client


def test_returns_normalized_and_sorted_places():
    result, client = _run_with_payload(
        {
            "elements": [
                {
                    "type": "node",
                    "id": 2,
                    "lat": 12.86,
                    "lon": 75.61,
                    "tags": {"amenity": "pharmacy", "name": "Pharmacy"},
                },
                {
                    "type": "node",
                    "id": 1,
                    "lat": 12.85,
                    "lon": 75.60,
                    "tags": {"amenity": "hospital", "name": "Hospital"},
                },
                {
                    "type": "node",
                    "id": 3,
                    "lat": 12.85,
                    "lon": 75.60,
                    "tags": {"amenity": "police"},
                },
            ]
        }
    )

    assert result["count"] == 2
    assert result["source"] == "OpenStreetMap"
    assert result["places"][0]["name"] == "Hospital"
    assert result["places"][1]["name"] == "Pharmacy"

    query = client.post.call_args.kwargs["data"]["data"]
    assert '["amenity"="hospital"]' in query
    assert '["amenity"="pharmacy"]' in query
    assert '["amenity"="police"]' not in query


@pytest.mark.parametrize(
    "latitude,longitude,radius,categories",
    [
        (95, 75.6, 5000, ["hospital"]),
        (12.85, 181, 5000, ["hospital"]),
        (12.85, 75.6, 50, ["hospital"]),
        (12.85, 75.6, 5000, ["unknown"]),
    ],
)
def test_rejects_invalid_request_before_network(
    latitude, longitude, radius, categories
):
    with patch(
        "backend.app.services.safe_places_service.httpx.AsyncClient"
    ) as client_class:
        with pytest.raises(ValueError):
            asyncio.run(
                get_nearby_places(
                    latitude, longitude, radius, categories
                )
            )

        client_class.assert_not_called()


def test_handles_upstream_network_failure():
    client = AsyncMock()
    client.post.side_effect = httpx.ConnectError("network unavailable")

    with patch(
        "backend.app.services.safe_places_service.httpx.AsyncClient"
    ) as client_class:
        client_class.return_value.__aenter__.return_value = client

        with pytest.raises(SafePlacesError):
            asyncio.run(
                get_nearby_places(
                    12.85,
                    75.60,
                    categories=["hospital"],
                )
            )


@pytest.mark.parametrize("payload", [[], "invalid", None, {}])
def test_rejects_invalid_upstream_payload(payload):
    response = MagicMock()
    response.raise_for_status.return_value = None
    response.json.return_value = payload

    client = AsyncMock()
    client.post.return_value = response

    with patch(
        "backend.app.services.safe_places_service.httpx.AsyncClient"
    ) as client_class:
        client_class.return_value.__aenter__.return_value = client

        with pytest.raises(SafePlacesError):
            asyncio.run(
                get_nearby_places(
                    12.85,
                    75.60,
                    categories=["hospital"],
                )
            )
