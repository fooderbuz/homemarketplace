from typing import Any

from sqlalchemy import Float, cast, func
from sqlalchemy.sql.elements import ColumnElement

EARTH_RADIUS_KM = 6371.0


def haversine_km(
    lat_column: Any,
    lng_column: Any,
    lat: float,
    lng: float,
) -> ColumnElement:
    """Great-circle distance in kilometres, computed in PostgreSQL."""

    lat_rad = func.radians(cast(lat_column, Float))
    lng_rad = func.radians(cast(lng_column, Float))
    origin_lat_rad = func.radians(lat)

    return (
        EARTH_RADIUS_KM
        * 2
        * func.asin(
            func.sqrt(
                func.power(func.sin((lat_rad - origin_lat_rad) / 2), 2)
                + func.cos(origin_lat_rad)
                * func.cos(lat_rad)
                * func.power(func.sin((lng_rad - func.radians(lng)) / 2), 2)
            )
        )
    )


def haversine_km_py(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Great-circle distance in kilometres for already-fetched coordinates."""

    from math import asin, cos, radians, sin, sqrt

    lat1_rad, lat2_rad = radians(lat1), radians(lat2)
    delta_lat = radians(lat2 - lat1)
    delta_lng = radians(lng2 - lng1)
    a = sin(delta_lat / 2) ** 2 + cos(lat1_rad) * cos(lat2_rad) * sin(delta_lng / 2) ** 2
    return 2 * EARTH_RADIUS_KM * asin(sqrt(a))
