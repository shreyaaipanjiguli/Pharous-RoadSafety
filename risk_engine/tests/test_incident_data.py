
import pytest

from risk_engine.incident_data import load_incidents


def test_loads_all_twelve_incidents():
    incidents = load_incidents()

    assert len(incidents) == 12


def test_incident_ids_are_unique():
    incidents = load_incidents()
    ids = [incident["id"] for incident in incidents]

    assert len(ids) == len(set(ids))


def test_all_incidents_have_supported_hazard_types():
    incidents = load_incidents()

    supported_types = {
        "landslide",
        "falling_tree",
        "falling_rock",
        "flood",
    }

    assert {incident["type"] for incident in incidents} == supported_types


def test_incidents_have_unverified_provisional_coordinates():
    incidents = load_incidents()

    assert all(
        incident["latitude"] is not None
        and incident["longitude"] is not None
        for incident in incidents
    )

    assert all(
        incident["coordinate_verified"] is False
        for incident in incidents
    )

    assert all(
        incident["coordinate_precision"]
        and incident["coordinate_source"]
        and incident["coordinate_notes"]
        for incident in incidents
    )


def test_incident_dates_are_valid_iso_dates():
    from datetime import date

    incidents = load_incidents()

    for incident in incidents:
        assert date.fromisoformat(incident["date"])


def test_incidents_have_sources_and_notes():
    incidents = load_incidents()

    assert all(incident["source"] for incident in incidents)
    assert all(incident["notes"] for incident in incidents)
