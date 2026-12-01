"""Shared test fixtures.

Catalog tests run against a dedicated ``<database>_test`` database so the
development data is never touched. The database is created on demand, the
schema is rebuilt from the ORM metadata and the Flutter seed data is loaded.
"""

import asyncio
from collections.abc import AsyncIterator, Iterator

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import text
from sqlalchemy.engine import URL, make_url
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.pool import NullPool

from app import models as _models  # noqa: F401 - registers tables on Base.metadata
from app.core.config import get_settings
from app.core.db import Base, get_session
from app.main import app
from app.seed.runner import seed_catalog, seed_service_slots


def test_database_url() -> URL:
    url = make_url(get_settings().database_url)
    return url.set(database=f"{url.database}_test")


async def _prepare_database() -> None:
    test_url = test_database_url()
    database = str(test_url.database)

    admin_engine = create_async_engine(
        test_url.set(database="postgres"), isolation_level="AUTOCOMMIT"
    )
    try:
        async with admin_engine.connect() as connection:
            exists = await connection.scalar(
                text("SELECT 1 FROM pg_database WHERE datname = :name"), {"name": database}
            )
            if not exists:
                await connection.execute(text(f'CREATE DATABASE "{database}"'))
    finally:
        await admin_engine.dispose()

    engine = create_async_engine(test_url, poolclass=NullPool)
    try:
        async with engine.begin() as connection:
            await connection.run_sync(Base.metadata.drop_all)
            await connection.run_sync(Base.metadata.create_all)

        session_factory = async_sessionmaker(engine, expire_on_commit=False)
        async with session_factory() as session:
            await seed_catalog(session)
            await seed_service_slots(session)
    finally:
        await engine.dispose()


@pytest.fixture(scope="session")
def database_url() -> Iterator[str]:
    try:
        asyncio.run(_prepare_database())
    except Exception as exc:  # pragma: no cover - depends on local services
        pytest.skip(f"PostgreSQL is not available for integration tests: {exc}")
    yield test_database_url().render_as_string(hide_password=False)


@pytest.fixture
async def client(database_url: str) -> AsyncIterator[AsyncClient]:
    engine = create_async_engine(database_url, poolclass=NullPool)
    session_factory = async_sessionmaker(engine, expire_on_commit=False)

    async def override_session() -> AsyncIterator[AsyncSession]:
        async with session_factory() as session:
            yield session

    app.dependency_overrides[get_session] = override_session
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as http_client:
        yield http_client

    app.dependency_overrides.clear()
    await engine.dispose()
