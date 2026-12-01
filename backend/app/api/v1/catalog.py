from datetime import UTC, datetime
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.v1.presenters import (
    category_out,
    item_out,
    neighborhood_out,
    review_out,
    service_detail_out,
    service_out,
    slot_out,
    vendor_out,
)
from app.core.db import get_session
from app.core.pagination import Pagination, PaginationDep
from app.repositories import catalog as repo
from app.repositories.geo import haversine_km_py
from app.schemas.catalog import (
    CategoryOut,
    Department,
    ItemOut,
    NeighborhoodOut,
    ReviewOut,
    ServiceDetailOut,
    ServiceOut,
    SlotOut,
    VendorOut,
)
from app.schemas.common import Page, build_page_meta

router = APIRouter(tags=["catalog"])

SessionDep = Annotated[AsyncSession, Depends(get_session)]

LatQuery = Annotated[float | None, Query(ge=-90, le=90)]
LngQuery = Annotated[float | None, Query(ge=-180, le=180)]
RadiusQuery = Annotated[float | None, Query(ge=0, le=100)]


def _base_url(request: Request) -> str:
    return str(request.base_url)


def _page(data: list, total: int, pagination: Pagination) -> Page:
    return Page(
        data=data,
        meta=build_page_meta(pagination.page, pagination.limit, total),
    )


@router.get("/neighborhoods", response_model=list[NeighborhoodOut])
async def neighborhoods(
    request: Request,
    session: SessionDep,
    city: str | None = None,
    q: str | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> list[NeighborhoodOut]:
    origin = await repo.resolve_origin(session, None, lat, lng)
    rows = await repo.list_neighborhoods(session, origin, city=city, q=q)
    return [neighborhood_out(hood, makers, distance) for hood, makers, distance in rows]


@router.get("/categories", response_model=list[CategoryOut])
async def categories(
    request: Request,
    session: SessionDep,
    department: Department | None = None,
    q: str | None = None,
) -> list[CategoryOut]:
    rows = await repo.list_categories(session, department=department, q=q)
    base = _base_url(request)
    return [category_out(category, count, base) for category, count in rows]


@router.get("/items", response_model=Page[ItemOut])
async def items(
    request: Request,
    session: SessionDep,
    pagination: PaginationDep,
    area: str | None = None,
    radius_km: RadiusQuery = None,
    category: str | None = None,
    department: Department | None = None,
    q: str | None = None,
    pickup_today: bool | None = None,
    delivery: bool | None = None,
    sort: repo.SortOrder | None = None,
    vendor_id: str | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> Page[ItemOut]:
    origin = await repo.resolve_origin(session, area, lat, lng)
    rows, total = await repo.list_items(
        session,
        origin=origin,
        page=pagination.page,
        limit=pagination.limit,
        area=area,
        radius_km=radius_km,
        category=category,
        department=department,
        q=q,
        pickup_today=pickup_today,
        delivery=delivery,
        sort=sort,
        vendor_id=vendor_id,
    )
    base = _base_url(request)
    data = [
        item_out(item, vendor_name, category_name, distance, base)
        for item, vendor_name, category_name, distance in rows
    ]
    return _page(data, total, pagination)


@router.get("/items/{item_id}", response_model=ItemOut)
async def item_detail(
    request: Request,
    session: SessionDep,
    item_id: str,
    area: str | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> ItemOut:
    row = await repo.get_item(session, item_id)
    if row is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Item not found")

    item, vendor_name, category_name = row
    origin = await repo.resolve_origin(session, area, lat, lng)
    distance = None
    if origin is not None:
        vendor = await repo.get_vendor(session, item.vendor_id)
        if vendor is not None and vendor.lat is not None and vendor.lng is not None:
            distance = haversine_km_py(origin[0], origin[1], float(vendor.lat), float(vendor.lng))
    return item_out(item, vendor_name, category_name, distance, _base_url(request))


@router.get("/items/{item_id}/reviews", response_model=Page[ReviewOut])
async def item_reviews(
    session: SessionDep,
    item_id: str,
    pagination: PaginationDep,
) -> Page[ReviewOut]:
    if await repo.get_item(session, item_id) is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Item not found")
    rows, total = await repo.list_reviews(
        session, page=pagination.page, limit=pagination.limit, item_id=item_id
    )
    return _page([review_out(review, author) for review, author in rows], total, pagination)


@router.get("/vendors", response_model=Page[VendorOut])
async def vendors(
    request: Request,
    session: SessionDep,
    pagination: PaginationDep,
    area: str | None = None,
    radius_km: RadiusQuery = None,
    department: Department | None = None,
    q: str | None = None,
    sort: repo.SortOrder | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> Page[VendorOut]:
    origin = await repo.resolve_origin(session, area, lat, lng)
    rows, total = await repo.list_vendors(
        session,
        origin=origin,
        page=pagination.page,
        limit=pagination.limit,
        area=area,
        radius_km=radius_km,
        department=department,
        q=q,
        sort=sort,
    )
    base = _base_url(request)
    return _page([vendor_out(v, distance, base) for v, distance in rows], total, pagination)


@router.get("/vendors/{vendor_id}", response_model=VendorOut)
async def vendor_detail(
    request: Request,
    session: SessionDep,
    vendor_id: str,
    area: str | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> VendorOut:
    vendor = await repo.get_vendor(session, vendor_id)
    if vendor is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Vendor not found")

    origin = await repo.resolve_origin(session, area, lat, lng)
    distance = None
    if origin is not None and vendor.lat is not None and vendor.lng is not None:
        distance = haversine_km_py(origin[0], origin[1], float(vendor.lat), float(vendor.lng))
    return vendor_out(vendor, distance, _base_url(request))


@router.get("/vendors/{vendor_id}/items", response_model=Page[ItemOut])
async def vendor_items(
    request: Request,
    session: SessionDep,
    vendor_id: str,
    pagination: PaginationDep,
    area: str | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> Page[ItemOut]:
    if await repo.get_vendor(session, vendor_id) is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Vendor not found")

    origin = await repo.resolve_origin(session, area, lat, lng)
    rows, total = await repo.list_items(
        session,
        origin=origin,
        page=pagination.page,
        limit=pagination.limit,
        vendor_id=vendor_id,
        sort="nearby" if origin is not None else None,
    )
    base = _base_url(request)
    data = [
        item_out(item, vendor_name, category_name, distance, base)
        for item, vendor_name, category_name, distance in rows
    ]
    return _page(data, total, pagination)


@router.get("/vendors/{vendor_id}/reviews", response_model=Page[ReviewOut])
async def vendor_reviews(
    session: SessionDep,
    vendor_id: str,
    pagination: PaginationDep,
) -> Page[ReviewOut]:
    if await repo.get_vendor(session, vendor_id) is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Vendor not found")
    rows, total = await repo.list_reviews(
        session, page=pagination.page, limit=pagination.limit, vendor_id=vendor_id
    )
    return _page([review_out(review, author) for review, author in rows], total, pagination)


@router.get("/services", response_model=Page[ServiceOut])
async def services(
    request: Request,
    session: SessionDep,
    pagination: PaginationDep,
    area: str | None = None,
    radius_km: RadiusQuery = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> Page[ServiceOut]:
    origin = await repo.resolve_origin(session, area, lat, lng)
    rows, total = await repo.list_services(
        session,
        origin=origin,
        page=pagination.page,
        limit=pagination.limit,
        area=area,
        radius_km=radius_km,
    )
    base = _base_url(request)
    data = [
        service_out(service, vendor_name, distance, slots_left, base)
        for service, vendor_name, distance, slots_left in rows
    ]
    return _page(data, total, pagination)


@router.get("/services/{service_id}", response_model=ServiceDetailOut)
async def service_detail(
    request: Request,
    session: SessionDep,
    service_id: str,
    area: str | None = None,
    lat: LatQuery = None,
    lng: LngQuery = None,
) -> ServiceDetailOut:
    row = await repo.get_service(session, service_id)
    if row is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Service not found")

    service, vendor_name, slots_left = row
    origin = await repo.resolve_origin(session, area, lat, lng)
    distance = None
    if origin is not None and service.lat is not None and service.lng is not None:
        distance = haversine_km_py(origin[0], origin[1], float(service.lat), float(service.lng))

    slots = await repo.list_slots(session, service_id, datetime.now(UTC), None)
    return service_detail_out(service, vendor_name, distance, slots_left, slots, _base_url(request))


@router.get("/services/{service_id}/slots", response_model=list[SlotOut])
async def service_slots(
    session: SessionDep,
    service_id: str,
    starts_from: Annotated[datetime | None, Query(alias="from")] = None,
    starts_to: Annotated[datetime | None, Query(alias="to")] = None,
) -> list[SlotOut]:
    if await repo.get_service(session, service_id) is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, detail="Service not found")

    slots = await repo.list_slots(
        session,
        service_id,
        starts_from or datetime.now(UTC),
        starts_to,
    )
    return [slot_out(slot) for slot in slots]
