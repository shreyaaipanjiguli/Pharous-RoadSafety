"""API endpoints for nearby Safe Places."""
from fastapi import APIRouter, HTTPException, Query

from backend.app.services.safe_places_service import (
    ALL_CATEGORIES,
    SafePlacesError,
    get_nearby_places,
)

router = APIRouter(prefix="/safe-places", tags=["safe-places"])


@router.get("/nearby")
async def nearby_safe_places(
    latitude: float = Query(..., ge=-90, le=90),
    longitude: float = Query(..., ge=-180, le=180),
    radius_m: int = Query(5000, ge=100, le=20000),
    categories: str = Query(",".join(ALL_CATEGORIES)),
):
    selected = [item.strip() for item in categories.split(",") if item.strip()]

    if not selected or any(item not in ALL_CATEGORIES for item in selected):
        raise HTTPException(
            status_code=422,
            detail="Invalid Safe Places category",
        )

    try:
        return await get_nearby_places(
            latitude=latitude,
            longitude=longitude,
            radius_m=radius_m,
            categories=selected,
        )
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc)) from exc
    except SafePlacesError as exc:
        raise HTTPException(status_code=502, detail=str(exc)) from exc
