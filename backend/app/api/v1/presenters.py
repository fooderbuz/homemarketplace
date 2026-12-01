from app.models import Category, Item, Neighborhood, Review, Service, ServiceSlot, Vendor
from app.schemas.catalog import (
    CategoryOut,
    ItemOut,
    NeighborhoodOut,
    ReviewOut,
    ServiceDetailOut,
    ServiceOut,
    SlotOut,
    VendorOut,
)


def absolute_url(base_url: str, path: str | None) -> str | None:
    if not path:
        return None
    if path.startswith(("http://", "https://")):
        return path
    return f"{base_url.rstrip('/')}/{path.lstrip('/')}"


def neighborhood_out(
    neighborhood: Neighborhood,
    active_makers: int,
    distance_km: float | None,
) -> NeighborhoodOut:
    return NeighborhoodOut(
        id=neighborhood.id,
        city=neighborhood.city,
        name=neighborhood.name,
        pincode=neighborhood.pincode,
        lat=float(neighborhood.lat) if neighborhood.lat is not None else None,
        lng=float(neighborhood.lng) if neighborhood.lng is not None else None,
        active_makers=active_makers,
        distance_km=distance_km,
    )


def category_out(category: Category, item_count: int, base_url: str) -> CategoryOut:
    return CategoryOut(
        id=category.id,
        name=category.name,
        department=category.department,  # type: ignore[arg-type]
        image_url=absolute_url(base_url, category.image_url),
        sort_order=category.sort_order,
        item_count=item_count,
    )


def item_out(
    item: Item,
    vendor_name: str,
    category_name: str | None,
    distance_km: float | None,
    base_url: str,
) -> ItemOut:
    return ItemOut(
        id=item.id,
        title=item.title,
        category_id=item.category_id,
        category_name=category_name,
        department=item.department,  # type: ignore[arg-type]
        vendor_id=item.vendor_id,
        vendor_name=vendor_name,
        price_inr=item.price_inr,
        rating=float(item.rating),
        review_count=item.review_count,
        stock=item.stock,
        weight_or_spec=item.weight_or_spec,
        description=item.description,
        ingredients_or_care=item.ingredients_or_care,
        image_url=absolute_url(base_url, item.image_url),
        pickup_today=item.pickup_today,
        delivery_available=item.delivery_available,
        delivery_fee_inr=item.delivery_fee_inr,
        pickup_window=item.pickup_window,
        status=item.status,
        distance_km=distance_km,
    )


def vendor_out(vendor: Vendor, distance_km: float | None, base_url: str) -> VendorOut:
    return VendorOut(
        id=vendor.id,
        name=vendor.name,
        owner_name=vendor.owner_name,
        tagline=vendor.tagline,
        bio=vendor.bio,
        area=vendor.area,
        pincode=vendor.pincode,
        lat=float(vendor.lat) if vendor.lat is not None else None,
        lng=float(vendor.lng) if vendor.lng is not None else None,
        delivery_range_km=float(vendor.delivery_range_km),
        rating=float(vendor.rating),
        review_count=vendor.review_count,
        verified=vendor.verified,
        avatar_url=absolute_url(base_url, vendor.avatar_url),
        kitchen_info=vendor.kitchen_info,
        shop_open=vendor.shop_open,
        distance_km=distance_km,
    )


def slot_out(slot: ServiceSlot) -> SlotOut:
    return SlotOut(
        id=slot.id,
        starts_at=slot.starts_at,
        capacity=slot.capacity,
        booked_count=slot.booked_count,
        slots_left=max(slot.capacity - slot.booked_count, 0),
    )


def service_out(
    service: Service,
    vendor_name: str,
    distance_km: float | None,
    slots_left: int,
    base_url: str,
) -> ServiceOut:
    return ServiceOut(
        id=service.id,
        title=service.title,
        vendor_id=service.vendor_id,
        vendor_name=vendor_name,
        area=service.area,
        lat=float(service.lat) if service.lat is not None else None,
        lng=float(service.lng) if service.lng is not None else None,
        distance_km=distance_km,
        range_km=float(service.range_km),
        price_inr=service.price_inr,
        home_visit_extra_inr=service.home_visit_extra_inr,
        duration_label=service.duration_label,
        included_details=service.included_details,
        image_url=absolute_url(base_url, service.image_url),
        rating=float(service.rating),
        review_count=service.review_count,
        slots_left=slots_left,
    )


def service_detail_out(
    service: Service,
    vendor_name: str,
    distance_km: float | None,
    slots_left: int,
    slots: list[ServiceSlot],
    base_url: str,
) -> ServiceDetailOut:
    return ServiceDetailOut(
        **service_out(service, vendor_name, distance_km, slots_left, base_url).model_dump(),
        slots=[slot_out(slot) for slot in slots],
    )


def review_out(review: Review, author_name: str) -> ReviewOut:
    return ReviewOut(
        id=review.id,
        author_name=author_name,
        rating=review.rating,
        body=review.body,
        created_at=review.created_at,
    )
