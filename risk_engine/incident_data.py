import csv
from datetime import date
from math import isfinite
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[1]
INCIDENT_DATA_FILE = PROJECT_ROOT / "data" / "incidents.csv"

REQUIRED_COLUMNS = {
    "id", "date", "type", "location", "latitude", "longitude",
    "source", "notes", "coordinate_precision", "coordinate_source",
    "coordinate_verified", "coordinate_notes", "route_scope",
}


def load_incidents():
    """Load and validate historical incident records."""
    incidents = []
    seen_ids = set()

    with open(INCIDENT_DATA_FILE, "r", encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)

        if not reader.fieldnames:
            raise ValueError("Incident CSV is empty or has no header")

        missing_columns = REQUIRED_COLUMNS - set(reader.fieldnames)
        if missing_columns:
            raise ValueError(f"Missing incident columns: {sorted(missing_columns)}")

        for row_number, row in enumerate(reader, start=2):
            incident_id = row["id"].strip()
            if not incident_id or incident_id in seen_ids:
                raise ValueError(f"Missing or duplicate incident ID on row {row_number}")
            seen_ids.add(incident_id)

            try:
                incident_date = date.fromisoformat(row["date"].strip())
            except (ValueError, TypeError, AttributeError) as error:
                raise ValueError(f"Invalid incident date on row {row_number}") from error

            for field in (
                "type", "location", "source", "notes",
                "coordinate_precision", "coordinate_source", "coordinate_notes",
            ):
                if not row[field] or not row[field].strip():
                    raise ValueError(f"Missing '{field}' on row {row_number}")

            route_scope = row["route_scope"].strip().casefold()
            if route_scope not in {"in_scope", "out_of_scope", "unknown"}:
                raise ValueError(f"Invalid route_scope on row {row_number}")

            verified_text = row["coordinate_verified"].strip().casefold()
            if verified_text not in {"true", "false"}:
                raise ValueError(f"Invalid coordinate_verified on row {row_number}")
            coordinate_verified = verified_text == "true"

            latitude_text = row["latitude"].strip()
            longitude_text = row["longitude"].strip()

            if bool(latitude_text) != bool(longitude_text):
                raise ValueError(f"Incomplete coordinates on row {row_number}")

            latitude = longitude = None
            if latitude_text and longitude_text:
                try:
                    latitude = float(latitude_text)
                    longitude = float(longitude_text)
                except ValueError as error:
                    raise ValueError(f"Invalid coordinates on row {row_number}") from error

                if (
                    not isfinite(latitude)
                    or not isfinite(longitude)
                    or not -90 <= latitude <= 90
                    or not -180 <= longitude <= 180
                ):
                    raise ValueError(f"Coordinates out of range on row {row_number}")

            if coordinate_verified and latitude is None:
                raise ValueError(f"Verified coordinates missing on row {row_number}")

            incidents.append({
                "id": incident_id,
                "date": incident_date.isoformat(),
                "type": row["type"].strip().casefold(),
                "location": row["location"].strip(),
                "latitude": latitude,
                "longitude": longitude,
                "source": row["source"].strip(),
                "notes": row["notes"].strip(),
                "coordinate_precision": row["coordinate_precision"].strip(),
                "coordinate_source": row["coordinate_source"].strip(),
                "coordinate_verified": coordinate_verified,
                "coordinate_notes": row["coordinate_notes"].strip(),
                "route_scope": route_scope,
            })

    return incidents
