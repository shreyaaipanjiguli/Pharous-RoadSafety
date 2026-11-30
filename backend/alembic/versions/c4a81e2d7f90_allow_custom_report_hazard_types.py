"""allow custom report hazard types

Revision ID: c4a81e2d7f90
Revises: 913a0154b597
"""

from alembic import op


revision = "c4a81e2d7f90"
down_revision = "913a0154b597"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.drop_constraint(
        "ck_reports_type",
        "reports",
        type_="check",
    )


def downgrade() -> None:
    # Existing custom values must be converted before downgrading.
    op.create_check_constraint(
        "ck_reports_type",
        "reports",
        "type IN ('landslide', 'falling_rock', 'blockage')",
    )
