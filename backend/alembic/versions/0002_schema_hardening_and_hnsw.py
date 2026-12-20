"""Harden check constraints, drop duplicate firebase_uid constraint, and add HNSW index.

Revision ID: 0002_schema_hardening_and_hnsw
Revises: 0001_initial_schema
Create Date: 2026-12-20

"""

from collections.abc import Sequence

from alembic import op

revision: str = "0002_schema_hardening_and_hnsw"
down_revision: str | None = "0001_initial_schema"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    # ix_users_firebase_uid already enforces uniqueness on users.firebase_uid
    op.execute("ALTER TABLE users DROP CONSTRAINT IF EXISTS users_firebase_uid_key")

    op.create_check_constraint(
        "ck_documents_status",
        "documents",
        "status IN ('uploaded', 'processing', 'ready', 'failed')",
    )
    op.create_check_constraint(
        "ck_messages_role",
        "messages",
        "role IN ('user', 'assistant', 'system')",
    )
    op.create_check_constraint(
        "ck_quizzes_difficulty",
        "quizzes",
        "difficulty IN ('beginner', 'intermediate', 'advanced')",
    )
    op.create_check_constraint(
        "ck_quiz_results_score_bounds",
        "quiz_results",
        "score >= 0 AND total_questions > 0 AND score <= total_questions",
    )
    op.create_check_constraint(
        "ck_study_sessions_duration_non_negative",
        "study_sessions",
        "duration_minutes >= 0",
    )
    op.create_check_constraint(
        "ck_study_goals_target_positive",
        "study_goals",
        "target_minutes_per_day > 0",
    )

    op.create_index(
        "ix_document_chunks_embedding_hnsw",
        "document_chunks",
        ["embedding"],
        unique=False,
        postgresql_using="hnsw",
        postgresql_ops={"embedding": "vector_cosine_ops"},
    )


def downgrade() -> None:
    op.drop_index("ix_document_chunks_embedding_hnsw", table_name="document_chunks")
    op.drop_constraint("ck_study_goals_target_positive", "study_goals", type_="check")
    op.drop_constraint(
        "ck_study_sessions_duration_non_negative", "study_sessions", type_="check"
    )
    op.drop_constraint("ck_quiz_results_score_bounds", "quiz_results", type_="check")
    op.drop_constraint("ck_quizzes_difficulty", "quizzes", type_="check")
    op.drop_constraint("ck_messages_role", "messages", type_="check")
    op.drop_constraint("ck_documents_status", "documents", type_="check")
    op.create_unique_constraint("users_firebase_uid_key", "users", ["firebase_uid"])
