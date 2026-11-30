from datetime import datetime, timezone
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, status
from geoalchemy2 import WKTElement
from sqlalchemy import func, or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload

from ..database import get_db
from ..models import IncidentHistory, Report, ReportVote, User
from ..schemas.admin import (
    AdminStatsResponse,
    AdminUserCreateRequest,
    IncidentUpdateRequest,
    UserBlockRequest,
)
from ..security.deps import require_admin
from ..security.passwords import hash_password
from .reports import is_suspicious_report

router = APIRouter(
    prefix="/admin",
    tags=["Admin"],
    responses={
        401: {"description": "Invalid or expired authentication token"},
        403: {"description": "Admin access required or user account is blocked"},
    },
)

DbSession = Annotated[Session, Depends(get_db)]
AdminUser = Annotated[User, Depends(require_admin)]


@router.post("/users", status_code=status.HTTP_201_CREATED)
def create_admin_user(
    request: AdminUserCreateRequest,
    db: DbSession,
    admin: AdminUser,
):
    """Create another administrator; only an authenticated admin may do this."""
    email = str(request.email).lower()

    existing = db.scalar(select(User.id).where(User.email == email))
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    user = User(
        name=request.name,
        email=email,
        password_hash=hash_password(request.password),
        role="admin",
        preferred_language=request.preferred_language,
        is_blocked=False,
    )
    db.add(user)

    try:
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    return {
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "role": user.role,
        "preferred_language": user.preferred_language,
        "is_blocked": user.is_blocked,
        "created_at": user.created_at,
        "trust_score": user.trust_score,
    }


@router.get("/users")
def get_admin_users(
    db: DbSession,
    admin: AdminUser,
    search: str | None = Query(default=None, max_length=150),
    role: str | None = Query(default=None, pattern="^(driver|admin)$"),
    is_blocked: bool | None = None,
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
):
    """Return a searchable, paginated directory of registered accounts."""
    query = select(User)

    if search and search.strip():
        term = f"%{search.strip()}%"
        query = query.where(
            or_(
                User.name.ilike(term),
                User.email.ilike(term),
            )
        )

    if role is not None:
        query = query.where(User.role == role)

    if is_blocked is not None:
        query = query.where(User.is_blocked.is_(is_blocked))

    users = db.scalars(
        query.order_by(User.created_at.desc(), User.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()

    return [
        {
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "role": user.role,
            "preferred_language": user.preferred_language,
            "is_blocked": user.is_blocked,
            "created_at": user.created_at,
            "trust_score": user.trust_score,
        }
        for user in users
    ]


@router.get("/reports")
def get_all_admin_reports(
    db: DbSession,
    admin: AdminUser,
    search: str | None = Query(default=None, max_length=300),
    status_filter: str | None = Query(
        default=None,
        alias="status",
        pattern="^(active|cleared|rejected)$",
    ),
    report_type: str | None = Query(
        default=None,
        alias="type",
        pattern="^(landslide|falling_rock|blockage)$",
    ),
    limit: int = Query(default=100, ge=1, le=500),
    offset: int = Query(default=0, ge=0),
):
    """Return all report statuses for administrative review and audit."""
    confirm_count = (
        select(func.count(ReportVote.id))
        .where(
            ReportVote.report_id == Report.id,
            ReportVote.vote == "confirm",
        )
        .correlate(Report)
        .scalar_subquery()
    )

    clear_count = (
        select(func.count(ReportVote.id))
        .where(
            ReportVote.report_id == Report.id,
            ReportVote.vote == "clear",
        )
        .correlate(Report)
        .scalar_subquery()
    )

    query = (
        select(
            Report,
            User.name.label("author"),
            func.ST_Y(Report.geom).label("latitude"),
            func.ST_X(Report.geom).label("longitude"),
            confirm_count.label("confirm_votes"),
            clear_count.label("clear_votes"),
        )
        .outerjoin(User, User.id == Report.user_id)
    )

    if search and search.strip():
        term = f"%{search.strip()}%"
        query = query.where(
            or_(
                Report.description.ilike(term),
                Report.type.ilike(term),
                User.name.ilike(term),
                User.email.ilike(term),
            )
        )

    if status_filter is not None:
        query = query.where(Report.status == status_filter)

    if report_type is not None:
        query = query.where(Report.type == report_type)

    rows = db.execute(
        query.order_by(Report.created_at.desc(), Report.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()

    return [
        {
            "id": row.Report.id,
            "user_id": row.Report.user_id,
            "author": row.author,
            "type": row.Report.type,
            "severity": row.Report.severity,
            "description": row.Report.description,
            "photo_url": row.Report.photo_url,
            "status": row.Report.status,
            "created_at": row.Report.created_at,
            "expires_at": row.Report.expires_at,
            "latitude": row.latitude,
            "longitude": row.longitude,
            "confirm_votes": row.confirm_votes,
            "clear_votes": row.clear_votes,
        }
        for row in rows
    ]


@router.put("/users/{user_id}/block")
def set_user_block_status(
    user_id: int,
    payload: UserBlockRequest,
    db: DbSession,
    admin: AdminUser,
):
    if user_id == admin.id and payload.is_blocked:
        raise HTTPException(
            status_code=400,
            detail="Admins cannot block or unblock their own account",
        )

    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    user.is_blocked = payload.is_blocked
    db.commit()
    db.refresh(user)

    return {
        "id": user.id,
        "is_blocked": user.is_blocked,
    }


@router.get("/reports/suspicious")
def get_suspicious_reports(
    db: DbSession,
    admin: AdminUser,
):
    reports = db.scalars(
        select(Report)
        .options(joinedload(Report.user))
        .order_by(Report.created_at.desc(), Report.id.desc())
    ).unique().all()

    results = []

    for report in reports:
        if not is_suspicious_report(db, report):
            continue

        vote_rows = db.execute(
            select(ReportVote.vote, func.count(ReportVote.id))
            .where(ReportVote.report_id == report.id)
            .group_by(ReportVote.vote)
        ).all()

        vote_counts = {vote: count for vote, count in vote_rows}

        latitude = None
        longitude = None

        if report.geom is not None:
            latitude, longitude = db.execute(
                select(
                    func.ST_Y(Report.geom),
                    func.ST_X(Report.geom),
                ).where(Report.id == report.id)
            ).one()

        results.append(
            {
                "id": report.id,
                "user_id": report.user_id,
                "author": report.user.name if report.user else None,
                "type": report.type,
                "severity": report.severity,
                "description": report.description,
                "status": report.status,
                "created_at": report.created_at,
                "expires_at": report.expires_at,
                "latitude": latitude,
                "longitude": longitude,
                "confirm_votes": vote_counts.get("confirm", 0),
                "clear_votes": vote_counts.get("clear", 0),
            }
        )

    return results


@router.delete("/reports/{report_id}")
def reject_report(
    report_id: int,
    db: DbSession,
    admin: AdminUser,
):
    report = db.get(Report, report_id)
    if report is None:
        raise HTTPException(status_code=404, detail="Report not found")

    report.status = "rejected"
    db.commit()
    db.refresh(report)

    return {
        "id": report.id,
        "status": report.status,
        "message": "Report rejected successfully",
    }


@router.put("/reports/{report_id}/clear")
def clear_report_admin(
    report_id: int,
    db: DbSession,
    admin: AdminUser,
):
    report = db.get(Report, report_id)
    if report is None:
        raise HTTPException(status_code=404, detail="Report not found")

    report.status = "cleared"
    db.commit()
    db.refresh(report)

    return {
        "id": report.id,
        "status": report.status,
        "message": "Report cleared successfully",
    }


@router.put("/incidents/{incident_id}")
def update_incident(
    incident_id: int,
    payload: IncidentUpdateRequest,
    db: DbSession,
    admin: AdminUser,
):
    incident = db.get(IncidentHistory, incident_id)
    if incident is None:
        raise HTTPException(status_code=404, detail="Incident not found")

    changes = payload.model_dump(exclude_unset=True)

    latitude_provided = "latitude" in changes
    longitude_provided = "longitude" in changes

    latitude = changes.pop("latitude", None)
    longitude = changes.pop("longitude", None)
    confidence = changes.pop("location_confidence", None)

    required_fields = {
        "type",
        "incident_date",
        "location_name",
        "source",
    }

    for field in required_fields:
        if field in changes and changes[field] is None:
            raise HTTPException(
                status_code=422,
                detail=f"{field} cannot be null",
            )

    if latitude is not None and longitude is not None:
        changes["geom"] = WKTElement(
            f"POINT({longitude} {latitude})",
            srid=4326,
        )
        changes["location_confidence"] = confidence
    elif latitude_provided and longitude_provided:
        changes["geom"] = None
        changes["location_confidence"] = "unknown"

    for field, value in changes.items():
        setattr(incident, field, value)

    db.commit()
    db.refresh(incident)

    latitude = None
    longitude = None

    if incident.geom is not None:
        latitude, longitude = db.execute(
            select(
                func.ST_Y(IncidentHistory.geom),
                func.ST_X(IncidentHistory.geom),
            ).where(IncidentHistory.id == incident.id)
        ).one()

    return {
        "id": incident.id,
        "type": incident.type,
        "incident_date": incident.incident_date,
        "location_name": incident.location_name,
        "source": incident.source,
        "notes": incident.notes,
        "latitude": latitude,
        "longitude": longitude,
        "location_confidence": incident.location_confidence,
    }


@router.get("/hazards")
def get_active_hazards(
    db: DbSession,
    admin: AdminUser,
):
    now = datetime.now(timezone.utc)

    rows = db.execute(
        select(
            Report.id,
            Report.user_id,
            Report.type,
            Report.severity,
            Report.description,
            Report.status,
            Report.created_at,
            Report.expires_at,
            func.ST_Y(Report.geom).label("latitude"),
            func.ST_X(Report.geom).label("longitude"),
        )
        .where(
            Report.status == "active",
            Report.geom.is_not(None),
            or_(
                Report.expires_at.is_(None),
                Report.expires_at > now,
            ),
        )
        .order_by(Report.created_at.desc())
    ).all()

    return [dict(row._mapping) for row in rows]


@router.get("/stats", response_model=AdminStatsResponse)
def get_admin_stats(
    db: DbSession,
    admin: AdminUser,
):
    now = datetime.now(timezone.utc)

    total_users = db.scalar(
        select(func.count(User.id))
    ) or 0

    blocked_users = db.scalar(
        select(func.count(User.id)).where(User.is_blocked.is_(True))
    ) or 0

    total_reports = db.scalar(
        select(func.count(Report.id))
    ) or 0

    active_reports = db.scalar(
        select(func.count(Report.id)).where(
            Report.status == "active",
            or_(
                Report.expires_at.is_(None),
                Report.expires_at > now,
            ),
        )
    ) or 0

    # Active hazards must have coordinates, matching GET /admin/hazards.
    active_hazards = db.scalar(
        select(func.count(Report.id)).where(
            Report.status == "active",
            Report.geom.is_not(None),
            or_(
                Report.expires_at.is_(None),
                Report.expires_at > now,
            ),
        )
    ) or 0

    status_rows = db.execute(
        select(Report.status, func.count(Report.id))
        .group_by(Report.status)
    ).all()

    type_rows = db.execute(
        select(Report.type, func.count(Report.id))
        .group_by(Report.type)
    ).all()

    day_rows = db.execute(
        select(
            func.date(Report.created_at),
            func.count(Report.id),
        )
        .group_by(func.date(Report.created_at))
        .order_by(func.date(Report.created_at))
    ).all()

    reports_by_status = {
        report_status: count
        for report_status, count in status_rows
    }

    reports_by_type = {
        report_type: count
        for report_type, count in type_rows
    }

    reports_by_day = {
        str(day): count
        for day, count in day_rows
    }

    return AdminStatsResponse(
        total_users=total_users,
        blocked_users=blocked_users,
        total_reports=total_reports,
        active_reports=active_reports,
        cleared_reports=reports_by_status.get("cleared", 0),
        rejected_reports=reports_by_status.get("rejected", 0),
        active_hazards=active_hazards,
        reports_by_type=reports_by_type,
        reports_by_status=reports_by_status,
        reports_by_day=reports_by_day,
    )
