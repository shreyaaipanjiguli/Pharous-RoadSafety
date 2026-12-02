
"""Database-backed risk flags for a route segment."""

from typing import Any
import math

from geoalchemy2 import Geography
from sqlalchemy import case, cast, func, select
from sqlalchemy.orm import Session

from ..models.incident import IncidentHistory
from ..models.report import Report
from ..models.segment import RoadSegment
from risk_engine.scorer import calculate_risk, load_rules


DEFAULT_PROXIMITY_M = 500.0

HISTORICAL_HAZARD_TYPES = (
    "landslide",
    "falling_rock",
    "falling_tree",
    "flood",
)


def _validate_coordinate(point: list[float], name: str) -> None:
    if not isinstance(point, (list, tuple)) or len(point) != 2:
        raise ValueError(f"{name} must be a [longitude, latitude] pair")

    lon, lat = point
    if (
        isinstance(lon, bool) or isinstance(lat, bool)
        or not isinstance(lon, (int, float))
        or not isinstance(lat, (int, float))
        or not math.isfinite(lon) or not math.isfinite(lat)
        or not -180 <= lon <= 180
        or not -90 <= lat <= 90
    ):
        raise ValueError(f"{name} contains invalid longitude or latitude")


def assess_segment_risk(
    db: Session,
    start: list[float],
    end: list[float],
    *,
    coordinates: list[list[float]] | None = None,
    slope_percent: float | None = None,
    slope_threshold_percent: float | None = None,
    heavy_rain: bool | None = None,
    low_visibility: bool | None = None,
    heavy_traffic: bool | None = None,
    proximity_m: float = DEFAULT_PROXIMITY_M,
) -> dict[str, Any]:
    """Assess a segment without treating unknown inputs as safe.

    Spatial checks use the complete LineString when coordinates are supplied.

    Historical hazards are considered unknown when unlocated supported hazard
    records exist and no nearby geocoded incident can be confirmed.
    """

    # Validate proximity.
    if (
        isinstance(proximity_m, bool)
        or not isinstance(proximity_m, (int, float))
        or not math.isfinite(proximity_m)
        or proximity_m <= 0
    ):
        raise ValueError("proximity_m must be a finite number greater than zero")

    # Validate endpoints and all route coordinates.
    _validate_coordinate(start, "start")
    _validate_coordinate(end, "end")
    if len(start) != 2 or len(end) != 2:
        raise ValueError(
            "Segment endpoints must be [longitude, latitude]"
        )

    def validate_point(point: Any) -> list[float]:
        if not isinstance(point, (list, tuple)) or len(point) != 2:
            raise ValueError(
                "Segment coordinates must be [longitude, latitude] pairs"
            )

        try:
            lon, lat = float(point[0]), float(point[1])
        except (TypeError, ValueError, OverflowError) as exc:
            raise ValueError("Coordinates must be numeric") from exc

        if (
            not math.isfinite(lon)
            or not math.isfinite(lat)
            or not -180 <= lon <= 180
            or not -90 <= lat <= 90
        ):
            raise ValueError(
                "Coordinates must be finite and within valid ranges"
            )

        return [lon, lat]

    start = validate_point(start)
    end = validate_point(end)

    segment_coordinates = (
        [validate_point(point) for point in coordinates]
        if coordinates is not None
        else [start, end]
    )

    if len(segment_coordinates) < 2:
        raise ValueError(
            "Segment must contain at least two coordinates"
        )

    for index, point in enumerate(segment_coordinates):
        _validate_coordinate(point, f"coordinates[{index}]")

    # Build the complete route segment geometry.
    coordinate_text = ", ".join(
        f"{float(lon)} {float(lat)}"
        for lon, lat in segment_coordinates
    )

    segment_geom = func.ST_GeomFromText(
        f"LINESTRING({coordinate_text})",
        4326,
    )

    segment_geography = cast(
        segment_geom,
        Geography(srid=4326),
    )

    # Check for nearby geocoded historical landslide incidents.
    nearby_incident = db.scalar(
        select(IncidentHistory.id)
        .where(
            IncidentHistory.geom.is_not(None),
            func.lower(IncidentHistory.type).in_(HISTORICAL_HAZARD_TYPES),
            func.ST_DWithin(
                cast(
                    IncidentHistory.geom,
                    Geography(srid=4326),
                ),
                segment_geography,
                proximity_m,
            ),
        )
        .limit(1)
    )

    # Check whether any historical landslide records lack coordinates.
    unlocated_incident = db.scalar(
        select(IncidentHistory.id)
        .where(
            IncidentHistory.geom.is_(None),
            func.lower(IncidentHistory.type).in_(HISTORICAL_HAZARD_TYPES),
        )
        .limit(1)
    )

    if nearby_incident is not None:
        incident_nearby: bool | None = True
    elif unlocated_incident is not None:
        # Unlocated historical records only create uncertainty within the
        # geographic coverage of the historical road corridor.
        corridor_nearby = db.scalar(
            select(RoadSegment.id)
            .where(
                func.ST_DWithin(
                    cast(
                        RoadSegment.geom,
                        Geography(srid=4326),
                    ),
                    segment_geography,
                    proximity_m,
                ),
            )
            .limit(1)
        )
        incident_nearby = (
            None if corridor_nearby is not None else False
        )
    else:
        incident_nearby = False

    # Score nearby active community reports by severity.
    # Low=10, Medium=20, High=30; total is bounded by the overall risk maximum.
    report_points_query = (
        select(
            func.coalesce(
                func.sum(
                    case(
                        (Report.severity == 1, 10),
                        (Report.severity == 2, 20),
                        (Report.severity == 3, 30),
                        else_=0,
                    )
                ),
                0,
            )
        )
        .where(
            Report.geom.is_not(None),
            Report.status == "active",
            Report.type.in_([
                "landslide",
                "falling_rock",
                "blockage",
                "flooding",
                "fallen_tree",
                "road_cracks",
                "waterlogging",
                "damaged_road",
            ]),
            func.ST_DWithin(
                cast(
                    Report.geom,
                    Geography(srid=4326),
                ),
                segment_geography,
                proximity_m,
            ),
        )
    )
    raw_report_points = db.scalar(report_points_query)
    report_points = (
        min(100, int(raw_report_points))
        if isinstance(raw_report_points, (int, float))
        and not isinstance(raw_report_points, bool)
        else 0
    )
    hazard_nearby = report_points > 0
    # Classify steep slope.
    steep_slope: bool | None = None

    for value, name in (
        (slope_percent, "slope_percent"),
        (slope_threshold_percent, "slope_threshold_percent"),
    ):
        if value is not None and (
            isinstance(value, bool)
            or not isinstance(value, (int, float))
            or not math.isfinite(value)
        ):
            raise ValueError(f"{name} must be a finite number")

    if slope_threshold_percent is not None and slope_threshold_percent <= 0:
        raise ValueError(
            "slope_threshold_percent must be greater than zero"
        )

    if slope_percent is not None and slope_threshold_percent is not None:
        steep_slope = abs(slope_percent) >= slope_threshold_percent

    # Keep the existing six-boolean risk contract.
    flags = {
        "heavy_rain": heavy_rain,
        "landslide_history": incident_nearby,
        "steep_slope": steep_slope,
        "recent_hazard_report": hazard_nearby,
        "heavy_traffic": heavy_traffic,
        "low_visibility": low_visibility,
    }

    # Unknown inputs must not be interpreted as safe.
    missing_inputs = [
        name
        for name, value in flags.items()
        if value is None
    ]

    result: dict[str, Any] = {
        "risk_assessment": (
            "complete" if not missing_inputs else "incomplete"
        ),
        "risk_flags": flags,
        "risk_data_gaps": missing_inputs,
        "proximity_m": proximity_m,
    }

    scored = calculate_risk(**flags)
    result.update(scored)

    # Replace the fixed report contribution with the severity-weighted value.
    if report_points > 0 and "status" in scored:
        rules, risk_levels, max_score = load_rules()
        previous_points = rules["recent_hazard_report"]["points"]
        adjustment = report_points - previous_points

        for score_key in ("score", "known_score"):
            if isinstance(result.get(score_key), (int, float)):
                result[score_key] = max(
                    0,
                    min(max_score, result[score_key] + adjustment),
                )

        if scored.get("status") == "complete":
            adjusted_score = result["score"]
            result["level"] = next(
                name.capitalize()
                for name, bounds in risk_levels.items()
                if bounds["min"] <= adjusted_score <= bounds["max"]
            )

    return result
