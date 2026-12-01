"""OSRM routing with multiple waypoint-based driving alternatives."""

import asyncio
import math

import httpx

from ..core.config import settings

OSRM_TIMEOUT_SECONDS = 15.0
MAX_ROUTE_OPTIONS = 3
WAYPOINT_OFFSETS_METERS = (700.0, 1400.0, 2400.0)
MAX_DETOUR_RATIO = 3.0


class OSRMError(Exception):
    """Raised when the OSRM routing service fails."""


class OSRMTimeoutError(OSRMError):
    """Raised when the OSRM routing request times out."""


def _route_signature(route: dict) -> tuple:
    coordinates = route.get("geometry", {}).get("coordinates", [])
    return tuple(
        (round(p[0], 5), round(p[1], 5))
        for p in coordinates
        if isinstance(p, (list, tuple)) and len(p) >= 2
    )


def _make_waypoints(origin, destination):
    lon1, lat1 = origin
    lon2, lat2 = destination

    mid_lat = (lat1 + lat2) / 2
    mid_lon = (lon1 + lon2) / 2

    dx = (lon2 - lon1) * 111320 * math.cos(math.radians(mid_lat))
    dy = (lat2 - lat1) * 111320
    length = math.hypot(dx, dy)

    if length < 100:
        return []

    px = -dy / length
    py = dx / length
    lon_scale = 111320 * math.cos(math.radians(mid_lat))

    points = []
    for offset in WAYPOINT_OFFSETS_METERS:
        for direction in (1, -1):
            points.append((
                mid_lon + px * offset * direction / lon_scale,
                mid_lat + py * offset * direction / 111320,
            ))

    return points


async def _request_osrm(client, coordinates, alternatives):
    url = f"{settings.osrm_base_url}/route/v1/driving/{coordinates}"
    response = await client.get(
        url,
        params={
            "overview": "full",
            "geometries": "geojson",
            "steps": "true",
            "annotations": "true",
            "alternatives": str(alternatives).lower(),
        },
    )
    response.raise_for_status()

    try:
        data = response.json()
    except ValueError as exc:
        raise OSRMError("OSRM returned invalid JSON.") from exc

    if not isinstance(data, dict):
        raise OSRMError("OSRM returned an invalid response.")

    routes = data.get("routes")
    if (
        data.get("code") != "Ok"
        or not isinstance(routes, list)
        or not routes
        or not all(isinstance(route, dict) for route in routes)
    ):
        raise OSRMError("No valid route was found.")

    return data


async def get_route(origin, destination, alternatives=True):
    """Return up to three distinct real OSRM driving routes."""
    direct_coordinates = (
        f"{origin[0]},{origin[1]};{destination[0]},{destination[1]}"
    )

    try:
        async with httpx.AsyncClient(
            timeout=OSRM_TIMEOUT_SECONDS
        ) as client:
            data = await _request_osrm(
                client, direct_coordinates, alternatives
            )

            routes = list(data["routes"])
            signatures = {
                _route_signature(route) for route in routes
            }
            shortest_distance = min(
                (r.get("distance", 0) for r in routes), default=0
            )

            if alternatives and len(routes) < MAX_ROUTE_OPTIONS:
                requests = []
                for waypoint in _make_waypoints(origin, destination):
                    coordinates = (
                        f"{origin[0]},{origin[1]};"
                        f"{waypoint[0]},{waypoint[1]};"
                        f"{destination[0]},{destination[1]}"
                    )
                    requests.append(
                        _request_osrm(client, coordinates, False)
                    )

                results = await asyncio.gather(
                    *requests, return_exceptions=True
                )

                candidates = []
                for result in results:
                    if isinstance(result, BaseException):
                        continue
                    candidates.extend(result.get("routes", []))

                candidates.sort(key=lambda r: r.get("distance", float("inf")))

                for route in candidates:
                    signature = _route_signature(route)
                    distance = route.get("distance", 0)

                    if not signature or signature in signatures:
                        continue

                    if shortest_distance and distance > (
                        shortest_distance * MAX_DETOUR_RATIO
                    ):
                        continue

                    routes.append(route)
                    signatures.add(signature)

                    if len(routes) >= MAX_ROUTE_OPTIONS:
                        break

            routes.sort(key=lambda r: r.get("distance", float("inf")))
            data["routes"] = routes[:MAX_ROUTE_OPTIONS]
            print(f"[OSRM] Returning {len(data['routes'])} distinct routes")
            return data

    except httpx.TimeoutException as exc:
        raise OSRMTimeoutError("OSRM routing request timed out.") from exc
    except httpx.HTTPError as exc:
        raise OSRMError("OSRM routing service is unavailable.") from exc
