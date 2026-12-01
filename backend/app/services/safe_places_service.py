"""Nearby emergency and safety facilities from OpenStreetMap."""
import math
from typing import Any

import httpx


OVERPASS_URL = "https://ovp.dresel.systems/api-as/interpreter"
REQUEST_TIMEOUT_SECONDS = 35.0

CATEGORY_TAGS = {
    "hospital": [("amenity", "hospital")],
    "clinic": [("amenity", "clinic"), ("amenity", "doctors")],
    "police": [("amenity", "police")],
    "fire_station": [("amenity", "fire_station")],
    "pharmacy": [("amenity", "pharmacy")],
    "ambulance": [
        ("emergency", "ambulance_station"),
        ("amenity", "ambulance_station"),
    ],
}

ALL_CATEGORIES = tuple(CATEGORY_TAGS)


class SafePlacesError(RuntimeError):
    """Raised when nearby facilities cannot be retrieved."""


def _validate_coordinates(latitude: float, longitude: float) -> None:
    if not math.isfinite(latitude) or not -90 <= latitude <= 90:
        raise ValueError("Latitude must be finite and between -90 and 90")
    if not math.isfinite(longitude) or not -180 <= longitude <= 180:
        raise ValueError("Longitude must be finite and between -180 and 180")


def _distance_m(
    latitude1: float,
    longitude1: float,
    latitude2: float,
    longitude2: float,
) -> float:
    """Calculate great-circle distance using the Haversine formula."""
    earth_radius_m = 6_371_000
    lat1, lat2 = math.radians(latitude1), math.radians(latitude2)
    delta_lat = math.radians(latitude2 - latitude1)
    delta_lon = math.radians(longitude2 - longitude1)

    value = (
        math.sin(delta_lat / 2) ** 2
        + math.cos(lat1) * math.cos(lat2)
        * math.sin(delta_lon / 2) ** 2
    )
    return earth_radius_m * 2 * math.atan2(
        math.sqrt(value), math.sqrt(1 - value)
    )


def _build_query(
    latitude: float,
    longitude: float,
    radius_m: int,
    categories: list[str],
) -> str:
    clauses = []

    for category in categories:
        for key, value in CATEGORY_TAGS[category]:
            clauses.append(
                f'nwr(around:{radius_m},{latitude},{longitude})'
                f'["{key}"="{value}"];'
            )

    return (
        "[out:json][timeout:15];\n(\n"
        + "\n".join(clauses)
        + "\n);\nout center tags;"
    )


def _category_for(tags: dict[str, Any]) -> str | None:
    for category, tag_pairs in CATEGORY_TAGS.items():
        if any(tags.get(key) == value for key, value in tag_pairs):
            return category
    return None


def _normalize_element(
    element: dict[str, Any],
    origin_latitude: float,
    origin_longitude: float,
) -> dict[str, Any] | None:
    tags = element.get("tags")
    if not isinstance(tags, dict):
        return None

    category = _category_for(tags)
    if category is None:
        return None

    if element.get("id") is None:
        return None

    center = element.get("center", {})
    if not isinstance(center, dict):
        center = {}

    latitude = element.get("lat", center.get("lat"))
    longitude = element.get("lon", center.get("lon"))

    try:
        latitude = float(latitude)
        longitude = float(longitude)
        _validate_coordinates(latitude, longitude)
    except (TypeError, ValueError, OverflowError):
        return None

    address_parts = [
        tags.get(key)
        for key in (
            "addr:housenumber",
            "addr:street",
            "addr:suburb",
            "addr:city",
            "addr:postcode",
        )
        if tags.get(key)
    ]

    return {
        "id": f'{element.get("type", "element")}/{element.get("id")}',
        "name": tags.get("name") or f"Unnamed {category.replace('_', ' ')}",
        "category": category,
        "latitude": latitude,
        "longitude": longitude,
        "address": ", ".join(address_parts) or None,
        "distance_m": round(
            _distance_m(
                origin_latitude,
                origin_longitude,
                latitude,
                longitude,
            ),
            1,
        ),
    }


async def get_nearby_places(
    latitude: float,
    longitude: float,
    radius_m: int = 5000,
    categories: list[str] | None = None,
) -> dict[str, Any]:
    """Retrieve and normalize nearby OSM facilities."""
    try:
        latitude = float(latitude)
        longitude = float(longitude)
    except (TypeError, ValueError, OverflowError) as exc:
        raise ValueError("Coordinates must be numeric") from exc

    _validate_coordinates(latitude, longitude)

    if not isinstance(radius_m, int) or isinstance(radius_m, bool):
        raise ValueError("Radius must be an integer")
    if not 100 <= radius_m <= 20000:
        raise ValueError("Radius must be between 100 and 20000 metres")

    selected = categories or list(ALL_CATEGORIES)
    if not selected or any(item not in CATEGORY_TAGS for item in selected):
        raise ValueError("One or more Safe Places categories are invalid")

    query = _build_query(latitude, longitude, radius_m, selected)

    try:
        async with httpx.AsyncClient(
            timeout=REQUEST_TIMEOUT_SECONDS
        ) as client:
            response = await client.post(
                OVERPASS_URL,
                data={"data": query},
                headers={
                    "User-Agent": "PharosSafePlaces/1.0 (https://github.com/shreyaaipanjiguli/Pharous-RoadSafety)",
                    "Accept": "application/json",
                },
            )
            response.raise_for_status()
            payload = response.json()
    except (httpx.HTTPError, ValueError) as exc:
        raise SafePlacesError(
            "Unable to retrieve nearby facilities from OpenStreetMap"
        ) from exc

    if not isinstance(payload, dict):
        raise SafePlacesError("OpenStreetMap returned an invalid response")

    elements = payload.get("elements")
    if not isinstance(elements, list):
        raise SafePlacesError("OpenStreetMap response has no facility data")

    places = []
    seen = set()

    for element in elements:
        if not isinstance(element, dict):
            continue

        place = _normalize_element(
            element,
            latitude,
            longitude,
        )
        if (
            place is None
            or place["category"] not in selected
            or place["id"] in seen
        ):
            continue

        seen.add(place["id"])
        places.append(place)

    places.sort(key=lambda item: item["distance_m"])

    return {
        "places": places,
        "radius_m": radius_m,
        "count": len(places),
        "source": "OpenStreetMap",
    }
