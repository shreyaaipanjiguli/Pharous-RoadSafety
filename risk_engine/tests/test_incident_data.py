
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


def test_incident_coordinate_metadata_is_valid():
    incidents = load_incidents()

    for incident in incidents:
        assert (incident["latitude"] is None) == (incident["longitude"] is None)
        assert incident["coordinate_precision"]
        assert incident["coordinate_source"]
        assert incident["coordinate_notes"]

        if incident["coordinate_verified"]:
            assert incident["latitude"] is not None
            assert incident["longitude"] is not None


def test_unresolved_incidents_have_no_placeholder_coordinates():
    incidents = load_incidents()
    unresolved_ids = {"INC005", "INC007", "INC009", "INC010", "INC011"}

    for incident in incidents:
        if incident["id"] in unresolved_ids:
            assert incident["latitude"] is None
            assert incident["longitude"] is None
            assert incident["coordinate_verified"] is False


def test_verified_incident_is_out_of_scope():
    incidents = load_incidents()
    verified = [i for i in incidents if i["coordinate_verified"]]

    assert len(verified) == 1
    assert verified[0]["id"] == "INC004"
    assert verified[0]["route_scope"] == "out_of_scope"


def test_incident_dates_are_valid_iso_dates():
    from datetime import date

    incidents = load_incidents()

    for incident in incidents:
        assert date.fromisoformat(incident["date"])


def test_incidents_have_sources_and_notes():
    incidents = load_incidents()

    assert all(incident["source"] for incident in incidents)
    assert all(incident["notes"] for incident in incidents)
