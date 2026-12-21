"""Add conversation subject/difficulty and ai_usage_logs table.

Revision ID: 0003_tutor_usage_and_citations
Revises: 0002_schema_hardening_and_hnsw
Create Date: 2026-12-20

"""

from collections.abc import Sequence

import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

from alembic import op

revision: str = "0003_tutor_usage_and_citations"
down_revision: str | None = "0002_schema_hardening_and_hnsw"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column(
        "conversations",
        sa.Column("subject", sa.String(length=120), nullable=True),
    )
    op.add_column(
        "conversations",
        sa.Column(
            "difficulty",
            sa.String(length=24),
            nullable=False,
            server_default="beginner",
        ),
    )
    op.create_check_constraint(
        "ck_conversations_difficulty",
        "conversations",
        "difficulty IN ('beginner', 'intermediate', 'advanced')",
    )

    op.create_table(
        "ai_usage_logs",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "conversation_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("conversations.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("request_id", sa.String(length=64), nullable=False),
        sa.Column("provider", sa.String(length=32), nullable=False),
        sa.Column("model_name", sa.String(length=80), nullable=False),
        sa.Column(
            "prompt_tokens", sa.Integer(), nullable=False, server_default="0"
        ),
        sa.Column(
            "completion_tokens", sa.Integer(), nullable=False, server_default="0"
        ),
        sa.Column(
            "latency_ms", sa.Integer(), nullable=False, server_default="0"
        ),
        sa.Column(
            "status", sa.String(length=24), nullable=False, server_default="success"
        ),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.CheckConstraint(
            "status IN ('success', 'error', 'cancelled', 'timeout')",
            name="ck_ai_usage_logs_status",
        ),
        sa.CheckConstraint(
            "prompt_tokens >= 0 AND completion_tokens >= 0 AND latency_ms >= 0",
            name="ck_ai_usage_logs_non_negative",
        ),
    )
    op.create_index("ix_ai_usage_logs_user_id", "ai_usage_logs", ["user_id"])
    op.create_index(
        "ix_ai_usage_logs_conversation_id", "ai_usage_logs", ["conversation_id"]
    )


def downgrade() -> None:
    op.drop_index("ix_ai_usage_logs_conversation_id", table_name="ai_usage_logs")
    op.drop_index("ix_ai_usage_logs_user_id", table_name="ai_usage_logs")
    op.drop_table("ai_usage_logs")
    op.drop_constraint(
        "ck_conversations_difficulty", "conversations", type_="check"
    )
    op.drop_column("conversations", "difficulty")
    op.drop_column("conversations", "subject")
