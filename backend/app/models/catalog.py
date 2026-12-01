from __future__ import annotations

from datetime import datetime
from decimal import Decimal

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Integer,
    Numeric,
    String,
    Text,
    UniqueConstraint,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.core.db import Base
from app.models.mixins import IdMixin, TimestampMixin


class Neighborhood(IdMixin, TimestampMixin, Base):
    __tablename__ = "neighborhoods"

    city: Mapped[str] = mapped_column(String(120), default="Bengaluru", nullable=False)
    name: Mapped[str] = mapped_column(String(120), index=True, nullable=False)
    pincode: Mapped[str] = mapped_column(String(12), nullable=False)
    lat: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    lng: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))


class Category(IdMixin, TimestampMixin, Base):
    __tablename__ = "categories"

    name: Mapped[str] = mapped_column(String(80), nullable=False)
    department: Mapped[str] = mapped_column(String(20), index=True, nullable=False)
    image_url: Mapped[str | None] = mapped_column(String(500))
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    __table_args__ = (CheckConstraint("department IN ('food', 'craft')", name="ck_category_dept"),)


class Vendor(IdMixin, TimestampMixin, Base):
    __tablename__ = "vendors"

    user_id: Mapped[str | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"), index=True, nullable=True
    )
    name: Mapped[str] = mapped_column(String(120), index=True, nullable=False)
    owner_name: Mapped[str] = mapped_column(String(120), nullable=False)
    tagline: Mapped[str | None] = mapped_column(String(255))
    bio: Mapped[str | None] = mapped_column(Text)
    area: Mapped[str] = mapped_column(String(120), index=True, nullable=False)
    pincode: Mapped[str] = mapped_column(String(12), nullable=False)
    lat: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    lng: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    delivery_range_km: Mapped[Decimal] = mapped_column(
        Numeric(5, 2), default=Decimal("5.00"), nullable=False
    )
    rating: Mapped[Decimal] = mapped_column(Numeric(3, 2), default=Decimal("0.00"), nullable=False)
    review_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    verified: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    avatar_url: Mapped[str | None] = mapped_column(String(500))
    kitchen_info: Mapped[str | None] = mapped_column(Text)
    shop_open: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    upi_id: Mapped[str | None] = mapped_column(String(120))


class VendorApplication(IdMixin, TimestampMixin, Base):
    __tablename__ = "vendor_applications"

    user_id: Mapped[str] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), index=True, nullable=False
    )
    vendor_id: Mapped[str | None] = mapped_column(
        ForeignKey("vendors.id", ondelete="SET NULL"), index=True
    )
    shop_name: Mapped[str] = mapped_column(String(120), nullable=False)
    category: Mapped[str] = mapped_column(String(80), nullable=False)
    area: Mapped[str] = mapped_column(String(120), nullable=False)
    pincode: Mapped[str] = mapped_column(String(12), nullable=False)
    range_km: Mapped[Decimal] = mapped_column(Numeric(5, 2), nullable=False)
    badge_label: Mapped[str | None] = mapped_column(String(80))
    verification_summary: Mapped[str | None] = mapped_column(Text)
    status: Mapped[str] = mapped_column(String(20), default="pending", index=True, nullable=False)
    reviewed_by: Mapped[str | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"), index=True
    )
    reviewed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    __table_args__ = (
        CheckConstraint(
            "status IN ('pending', 'approved', 'rejected')", name="ck_application_status"
        ),
    )


class Item(IdMixin, TimestampMixin, Base):
    __tablename__ = "items"

    vendor_id: Mapped[str] = mapped_column(
        ForeignKey("vendors.id", ondelete="CASCADE"), index=True, nullable=False
    )
    category_id: Mapped[str | None] = mapped_column(
        ForeignKey("categories.id", ondelete="SET NULL"), index=True
    )
    title: Mapped[str] = mapped_column(String(160), index=True, nullable=False)
    department: Mapped[str] = mapped_column(String(20), index=True, nullable=False)
    price_inr: Mapped[int] = mapped_column(Integer, nullable=False)
    stock: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    weight_or_spec: Mapped[str | None] = mapped_column(String(80))
    description: Mapped[str | None] = mapped_column(Text)
    ingredients_or_care: Mapped[str | None] = mapped_column(Text)
    image_url: Mapped[str | None] = mapped_column(String(500))
    pickup_today: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    delivery_available: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    delivery_fee_inr: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    pickup_window: Mapped[str | None] = mapped_column(String(80))
    status: Mapped[str] = mapped_column(String(20), default="active", index=True, nullable=False)
    rating: Mapped[Decimal] = mapped_column(Numeric(3, 2), default=Decimal("0.00"), nullable=False)
    review_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    __table_args__ = (
        CheckConstraint("price_inr >= 0", name="ck_item_price_non_negative"),
        CheckConstraint("stock >= 0", name="ck_item_stock_non_negative"),
        CheckConstraint("department IN ('food', 'craft')", name="ck_item_dept"),
    )


class ItemImage(IdMixin, Base):
    __tablename__ = "item_images"

    item_id: Mapped[str] = mapped_column(
        ForeignKey("items.id", ondelete="CASCADE"), index=True, nullable=False
    )
    url: Mapped[str] = mapped_column(String(500), nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )


class Service(IdMixin, TimestampMixin, Base):
    __tablename__ = "services"

    vendor_id: Mapped[str] = mapped_column(
        ForeignKey("vendors.id", ondelete="CASCADE"), index=True, nullable=False
    )
    title: Mapped[str] = mapped_column(String(160), index=True, nullable=False)
    area: Mapped[str] = mapped_column(String(120), index=True, nullable=False)
    lat: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    lng: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    range_km: Mapped[Decimal] = mapped_column(Numeric(5, 2), nullable=False)
    price_inr: Mapped[int] = mapped_column(Integer, nullable=False)
    home_visit_extra_inr: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    duration_label: Mapped[str | None] = mapped_column(String(80))
    included_details: Mapped[str | None] = mapped_column(Text)
    image_url: Mapped[str | None] = mapped_column(String(500))
    status: Mapped[str] = mapped_column(String(20), default="active", index=True, nullable=False)
    rating: Mapped[Decimal] = mapped_column(Numeric(3, 2), default=Decimal("0.00"), nullable=False)
    review_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)


class ServiceSlot(IdMixin, Base):
    __tablename__ = "service_slots"

    service_id: Mapped[str] = mapped_column(
        ForeignKey("services.id", ondelete="CASCADE"), index=True, nullable=False
    )
    starts_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    capacity: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    booked_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)

    __table_args__ = (
        UniqueConstraint("service_id", "starts_at", name="uq_service_slot_start"),
        CheckConstraint("booked_count <= capacity", name="ck_slot_capacity"),
        CheckConstraint("capacity > 0", name="ck_slot_capacity_positive"),
    )
