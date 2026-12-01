from datetime import datetime
from typing import Literal

from pydantic import BaseModel

Department = Literal["food", "craft"]


class NeighborhoodOut(BaseModel):
    id: str
    city: str
    name: str
    pincode: str
    lat: float | None = None
    lng: float | None = None
    active_makers: int = 0
    distance_km: float | None = None


class CategoryOut(BaseModel):
    id: str
    name: str
    department: Department
    image_url: str | None = None
    sort_order: int
    item_count: int = 0


class VendorOut(BaseModel):
    id: str
    name: str
    owner_name: str
    tagline: str | None = None
    bio: str | None = None
    area: str
    pincode: str
    lat: float | None = None
    lng: float | None = None
    delivery_range_km: float
    rating: float
    review_count: int
    verified: bool
    avatar_url: str | None = None
    kitchen_info: str | None = None
    shop_open: bool
    distance_km: float | None = None


class ItemOut(BaseModel):
    id: str
    title: str
    category_id: str | None = None
    category_name: str | None = None
    department: Department
    vendor_id: str
    vendor_name: str
    price_inr: int
    rating: float
    review_count: int
    stock: int
    weight_or_spec: str | None = None
    description: str | None = None
    ingredients_or_care: str | None = None
    image_url: str | None = None
    pickup_today: bool
    delivery_available: bool
    delivery_fee_inr: int
    pickup_window: str | None = None
    status: str
    distance_km: float | None = None


class SlotOut(BaseModel):
    id: str
    starts_at: datetime
    capacity: int
    booked_count: int
    slots_left: int


class ServiceOut(BaseModel):
    id: str
    title: str
    vendor_id: str
    vendor_name: str
    area: str
    lat: float | None = None
    lng: float | None = None
    distance_km: float | None = None
    range_km: float
    price_inr: int
    home_visit_extra_inr: int
    duration_label: str | None = None
    included_details: str | None = None
    image_url: str | None = None
    rating: float
    review_count: int
    slots_left: int = 0


class ServiceDetailOut(ServiceOut):
    slots: list[SlotOut] = []


class ReviewOut(BaseModel):
    id: str
    author_name: str
    rating: int
    body: str | None = None
    created_at: datetime
