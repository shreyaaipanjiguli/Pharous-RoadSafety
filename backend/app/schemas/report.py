from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator


ReportStatus = Literal["active", "cleared", "rejected"]


class ReportCreate(BaseModel):
    type: str = Field(min_length=1, max_length=50)
    severity: int = Field(ge=1, le=3)
    description: str | None = Field(default=None, max_length=500)
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    photo_url: str | None = Field(default=None, max_length=500)

    @field_validator("type")
    @classmethod
    def validate_type(cls, value: str) -> str:
        value = value.strip()
        if not value or len(value) > 50:
            raise ValueError("Hazard type must contain 1 to 50 characters")
        if any(ord(char) < 32 for char in value):
            raise ValueError("Hazard type contains invalid characters")
        return value


class ReportResponse(BaseModel):
    id: int
    user_id: int
    type: str
    severity: int
    description: str | None
    photo_url: str | None
    latitude: float
    longitude: float
    status: ReportStatus
    created_at: datetime
    expires_at: datetime | None

    model_config = ConfigDict(from_attributes=True)


class ReportVoteCreate(BaseModel):
    vote: Literal["confirm", "clear"]


class ReportListResponse(ReportResponse):
    confirm_votes: int
    clear_votes: int
