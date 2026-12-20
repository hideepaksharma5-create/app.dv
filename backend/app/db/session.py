"""Lazy async SQLAlchemy engine and session factory."""

from collections.abc import AsyncIterator
from functools import lru_cache

from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from app.core.config import get_settings


@lru_cache
def get_engine() -> AsyncEngine:
    """Create and cache the async database engine lazily."""
    settings = get_settings()
    return create_async_engine(
        settings.database_url,
        pool_pre_ping=True,
        future=True,
    )


@lru_cache
def get_session_factory() -> async_sessionmaker[AsyncSession]:
    """Return a cached async session factory bound to the lazy engine."""
    return async_sessionmaker(
        bind=get_engine(),
        class_=AsyncSession,
        expire_on_commit=False,
    )


async def dispose_engine() -> None:
    """Dispose the cached database engine during application shutdown."""
    if get_engine.cache_info().currsize > 0:
        engine = get_engine()
        await engine.dispose()
        get_session_factory.cache_clear()
        get_engine.cache_clear()


async def get_db() -> AsyncIterator[AsyncSession]:
    """FastAPI dependency yielding a scoped async database session."""
    session_factory = get_session_factory()
    async with session_factory() as session:
        yield session
