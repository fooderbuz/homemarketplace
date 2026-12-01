from datetime import datetime, time, timedelta
from zoneinfo import ZoneInfo

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import SessionLocal, engine
from app.models import Category, Item, Neighborhood, Service, ServiceSlot, Vendor
from app.seed.seed_data import CATEGORIES, ITEMS, NEIGHBORHOODS, SERVICES, VENDORS

IST = ZoneInfo("Asia/Kolkata")


def upcoming_weekend_slots() -> list[tuple[datetime, int, int]]:
    """Saturday 10:00, Saturday 15:00 and Sunday 11:00 in IST."""

    now = datetime.now(IST)
    days_until_saturday = (5 - now.weekday()) % 7
    saturday = (now + timedelta(days=days_until_saturday)).date()
    sunday = saturday + timedelta(days=1)

    return [
        (datetime.combine(saturday, time(10, 0), tzinfo=IST), 4, 1),
        (datetime.combine(saturday, time(15, 0), tzinfo=IST), 4, 1),
        (datetime.combine(sunday, time(11, 0), tzinfo=IST), 4, 1),
    ]


async def seed_catalog(session: AsyncSession) -> None:
    for row in NEIGHBORHOODS:
        await session.merge(Neighborhood(**row))
    for row in CATEGORIES:
        await session.merge(Category(**row))
    await session.commit()

    for row in VENDORS:
        await session.merge(Vendor(**row))
    await session.commit()

    for row in ITEMS:
        await session.merge(Item(**row))
    await session.commit()

    for row in SERVICES:
        await session.merge(Service(**row))
    await session.commit()


async def seed_service_slots(session: AsyncSession) -> None:
    existing = await session.scalar(
        select(func.count())
        .select_from(ServiceSlot)
        .where(ServiceSlot.service_id == "service-pottery")
    )
    if existing:
        return

    for starts_at, capacity, booked in upcoming_weekend_slots():
        session.add(
            ServiceSlot(
                id=f"slot-pottery-{starts_at:%Y%m%d-%H%M}",
                service_id="service-pottery",
                starts_at=starts_at,
                capacity=capacity,
                booked_count=booked,
            )
        )
    await session.commit()


async def run_seed() -> None:
    async with SessionLocal() as session:
        await seed_catalog(session)
        await seed_service_slots(session)

        counts = {}
        for name, model in (
            ("neighborhoods", Neighborhood),
            ("categories", Category),
            ("vendors", Vendor),
            ("items", Item),
            ("services", Service),
            ("slots", ServiceSlot),
        ):
            counts[name] = int(await session.scalar(select(func.count()).select_from(model)) or 0)

    await engine.dispose()
    print("Seed complete: " + ", ".join(f"{name}={count}" for name, count in counts.items()))
