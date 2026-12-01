from datetime import datetime
from typing import Any, Literal

from sqlalchemy import Float, exists, func, literal, or_, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.sql.elements import ColumnElement

from app.models import (
    Category,
    Item,
    Neighborhood,
    Review,
    Service,
    ServiceSlot,
    User,
    Vendor,
)
from app.repositories.geo import haversine_km

SortOrder = Literal["nearby", "rating", "price_asc", "price_desc"]

Origin = tuple[float, float] | None


async def resolve_origin(
    session: AsyncSession,
    area: str | None,
    lat: float | None,
    lng: float | None,
) -> Origin:
    """Use explicit coordinates, else the coordinates of the selected area."""

    if lat is not None and lng is not None:
        return (lat, lng)
    if not area:
        return None

    row = (
        await session.execute(
            select(Neighborhood.lat, Neighborhood.lng)
            .where(func.lower(Neighborhood.name) == area.lower())
            .limit(1)
        )
    ).first()
    if row is None or row.lat is None or row.lng is None:
        return None
    return (float(row.lat), float(row.lng))


def _distance(
    lat_column: Any,
    lng_column: Any,
    origin: Origin,
) -> ColumnElement:
    if origin is None:
        return literal(None, Float)
    return haversine_km(lat_column, lng_column, origin[0], origin[1])


async def list_neighborhoods(
    session: AsyncSession,
    origin: Origin,
    city: str | None = None,
    q: str | None = None,
) -> list[tuple[Neighborhood, int, float | None]]:
    maker_count = (
        select(func.count(func.distinct(Vendor.id)))
        .where(func.lower(Vendor.area) == func.lower(Neighborhood.name))
        .scalar_subquery()
    )

    distance = _distance(Neighborhood.lat, Neighborhood.lng, origin)
    stmt = select(
        Neighborhood,
        maker_count.label("active_makers"),
        distance.label("distance_km"),
    )

    if city:
        stmt = stmt.where(func.lower(Neighborhood.city) == city.lower())
    if q:
        stmt = stmt.where(Neighborhood.name.ilike(f"%{q}%"))

    if origin is not None:
        stmt = stmt.order_by(distance.asc().nullslast(), Neighborhood.name)
    else:
        stmt = stmt.order_by(Neighborhood.name)

    rows = (await session.execute(stmt)).all()
    return [(row[0], int(row[1]), row[2]) for row in rows]


async def list_categories(
    session: AsyncSession,
    department: str | None = None,
    q: str | None = None,
) -> list[tuple[Category, int]]:
    item_count = (
        select(func.count(Item.id))
        .where(Item.category_id == Category.id, Item.status == "active")
        .scalar_subquery()
    )

    stmt = select(Category, item_count.label("item_count"))
    if department:
        stmt = stmt.where(Category.department == department)
    if q:
        stmt = stmt.where(Category.name.ilike(f"%{q}%"))
    stmt = stmt.order_by(Category.sort_order, Category.name)

    rows = (await session.execute(stmt)).all()
    return [(row[0], int(row[1])) for row in rows]


async def list_items(
    session: AsyncSession,
    *,
    origin: Origin,
    page: int,
    limit: int,
    area: str | None = None,
    radius_km: float | None = None,
    category: str | None = None,
    department: str | None = None,
    q: str | None = None,
    pickup_today: bool | None = None,
    delivery: bool | None = None,
    sort: SortOrder | None = None,
    vendor_id: str | None = None,
) -> tuple[list[tuple[Item, str, str | None, float | None]], int]:
    conditions = [Item.status == "active"]
    distance = _distance(Vendor.lat, Vendor.lng, origin)

    if vendor_id:
        conditions.append(Item.vendor_id == vendor_id)
    if area:
        conditions.append(func.lower(Vendor.area) == area.lower())
    if department:
        conditions.append(Item.department == department)
    if category:
        conditions.append(
            or_(Item.category_id == category, func.lower(Category.name) == category.lower())
        )
    if q:
        pattern = f"%{q}%"
        conditions.append(or_(Item.title.ilike(pattern), Item.description.ilike(pattern)))
    if pickup_today is not None:
        conditions.append(Item.pickup_today.is_(pickup_today))
    if delivery is not None:
        conditions.append(Item.delivery_available.is_(delivery))
    if radius_km is not None and origin is not None:
        conditions.append(distance <= radius_km)

    stmt = (
        select(
            Item,
            Vendor.name.label("vendor_name"),
            Category.name.label("category_name"),
            distance.label("distance_km"),
        )
        .join(Vendor, Item.vendor_id == Vendor.id)
        .outerjoin(Category, Item.category_id == Category.id)
        .where(*conditions)
    )

    if sort == "price_asc":
        stmt = stmt.order_by(Item.price_inr.asc(), Item.id)
    elif sort == "price_desc":
        stmt = stmt.order_by(Item.price_inr.desc(), Item.id)
    elif sort == "nearby" and origin is not None:
        stmt = stmt.order_by(distance.asc().nullslast(), Item.id)
    else:
        stmt = stmt.order_by(Item.rating.desc(), Item.review_count.desc(), Item.id)

    count_stmt = (
        select(func.count())
        .select_from(Item)
        .join(Vendor, Item.vendor_id == Vendor.id)
        .outerjoin(Category, Item.category_id == Category.id)
        .where(*conditions)
    )
    total = int(await session.scalar(count_stmt) or 0)

    rows = (await session.execute(stmt.offset((page - 1) * limit).limit(limit))).all()
    return [(row[0], row[1], row[2], row[3]) for row in rows], total


async def get_item(
    session: AsyncSession,
    item_id: str,
) -> tuple[Item, str, str | None] | None:
    row = (
        await session.execute(
            select(Item, Vendor.name, Category.name)
            .join(Vendor, Item.vendor_id == Vendor.id)
            .outerjoin(Category, Item.category_id == Category.id)
            .where(Item.id == item_id, Item.status == "active")
            .limit(1)
        )
    ).first()
    if row is None:
        return None
    return (row[0], row[1], row[2])


async def list_vendors(
    session: AsyncSession,
    *,
    origin: Origin,
    page: int,
    limit: int,
    area: str | None = None,
    radius_km: float | None = None,
    department: str | None = None,
    q: str | None = None,
    sort: SortOrder | None = None,
) -> tuple[list[tuple[Vendor, float | None]], int]:
    conditions = []
    distance = _distance(Vendor.lat, Vendor.lng, origin)

    if area:
        conditions.append(func.lower(Vendor.area) == area.lower())
    if q:
        pattern = f"%{q}%"
        conditions.append(
            or_(
                Vendor.name.ilike(pattern),
                Vendor.tagline.ilike(pattern),
                Vendor.bio.ilike(pattern),
            )
        )
    if department:
        has_items = exists(
            select(Item.id).where(
                Item.vendor_id == Vendor.id,
                Item.department == department,
                Item.status == "active",
            )
        )
        has_services = exists(
            select(Service.id).where(
                Service.vendor_id == Vendor.id,
                Service.status == "active",
            )
        )
        conditions.append(or_(has_items, has_services))
    if radius_km is not None and origin is not None:
        conditions.append(distance <= radius_km)

    stmt = select(Vendor, distance.label("distance_km")).where(*conditions)

    if sort == "nearby" and origin is not None:
        stmt = stmt.order_by(distance.asc().nullslast(), Vendor.id)
    else:
        stmt = stmt.order_by(Vendor.rating.desc(), Vendor.review_count.desc(), Vendor.id)

    count_stmt = select(func.count()).select_from(Vendor).where(*conditions)
    total = int(await session.scalar(count_stmt) or 0)

    rows = (await session.execute(stmt.offset((page - 1) * limit).limit(limit))).all()
    return [(row[0], row[1]) for row in rows], total


async def get_vendor(session: AsyncSession, vendor_id: str) -> Vendor | None:
    return await session.get(Vendor, vendor_id)


async def list_reviews(
    session: AsyncSession,
    *,
    page: int,
    limit: int,
    item_id: str | None = None,
    vendor_id: str | None = None,
) -> tuple[list[tuple[Review, str]], int]:
    conditions = []
    if item_id is not None:
        conditions.append(Review.item_id == item_id)
    if vendor_id is not None:
        conditions.append(Review.vendor_id == vendor_id)

    stmt = (
        select(Review, User.name)
        .join(User, Review.user_id == User.id)
        .where(*conditions)
        .order_by(Review.created_at.desc(), Review.id)
    )
    count_stmt = select(func.count()).select_from(Review).where(*conditions)
    total = int(await session.scalar(count_stmt) or 0)

    rows = (await session.execute(stmt.offset((page - 1) * limit).limit(limit))).all()
    return [(row[0], row[1]) for row in rows], total


async def list_services(
    session: AsyncSession,
    *,
    origin: Origin,
    page: int,
    limit: int,
    area: str | None = None,
    radius_km: float | None = None,
) -> tuple[list[tuple[Service, str, float | None, int]], int]:
    conditions = [Service.status == "active"]
    distance = _distance(Service.lat, Service.lng, origin)
    slots_left = (
        select(func.coalesce(func.sum(ServiceSlot.capacity - ServiceSlot.booked_count), 0))
        .where(
            ServiceSlot.service_id == Service.id,
            ServiceSlot.starts_at >= func.now(),
        )
        .scalar_subquery()
    )

    if area:
        conditions.append(func.lower(Service.area) == area.lower())
    if radius_km is not None and origin is not None:
        conditions.append(distance <= radius_km)

    stmt = (
        select(
            Service,
            Vendor.name.label("vendor_name"),
            distance.label("distance_km"),
            slots_left.label("slots_left"),
        )
        .join(Vendor, Service.vendor_id == Vendor.id)
        .where(*conditions)
    )

    if origin is not None:
        stmt = stmt.order_by(distance.asc().nullslast(), Service.id)
    else:
        stmt = stmt.order_by(Service.rating.desc(), Service.id)

    count_stmt = (
        select(func.count())
        .select_from(Service)
        .join(Vendor, Service.vendor_id == Vendor.id)
        .where(*conditions)
    )
    total = int(await session.scalar(count_stmt) or 0)

    rows = (await session.execute(stmt.offset((page - 1) * limit).limit(limit))).all()
    return [(row[0], row[1], row[2], int(row[3])) for row in rows], total


async def get_service(
    session: AsyncSession,
    service_id: str,
) -> tuple[Service, str, int] | None:
    slots_left = (
        select(func.coalesce(func.sum(ServiceSlot.capacity - ServiceSlot.booked_count), 0))
        .where(
            ServiceSlot.service_id == Service.id,
            ServiceSlot.starts_at >= func.now(),
        )
        .scalar_subquery()
    )
    row = (
        await session.execute(
            select(Service, Vendor.name, slots_left)
            .join(Vendor, Service.vendor_id == Vendor.id)
            .where(Service.id == service_id, Service.status == "active")
            .limit(1)
        )
    ).first()
    if row is None:
        return None
    return (row[0], row[1], int(row[2]))


async def list_slots(
    session: AsyncSession,
    service_id: str,
    starts_from: datetime | None,
    starts_to: datetime | None,
) -> list[ServiceSlot]:
    conditions = [
        ServiceSlot.service_id == service_id,
        ServiceSlot.booked_count < ServiceSlot.capacity,
    ]
    if starts_from is not None:
        conditions.append(ServiceSlot.starts_at >= starts_from)
    if starts_to is not None:
        conditions.append(ServiceSlot.starts_at <= starts_to)

    return list(
        (
            await session.execute(
                select(ServiceSlot).where(*conditions).order_by(ServiceSlot.starts_at)
            )
        ).scalars()
    )
