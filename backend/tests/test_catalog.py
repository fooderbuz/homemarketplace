import pytest
from httpx import AsyncClient

API = "/api/v1"

INDIRANAGAR = {"lat": 12.9784, "lng": 77.6408}


async def test_neighborhoods_seeded_and_sorted(client: AsyncClient) -> None:
    response = await client.get(f"{API}/neighborhoods", params={"city": "Bengaluru"})
    assert response.status_code == 200

    rows = response.json()
    assert [row["name"] for row in rows] == [
        "HSR Layout",
        "Indiranagar",
        "Jayanagar",
        "Koramangala",
        "Malleshwaram",
    ]
    indiranagar = next(row for row in rows if row["name"] == "Indiranagar")
    assert indiranagar["active_makers"] == 4
    assert indiranagar["pincode"] == "560038"


async def test_neighborhoods_ordered_by_distance(client: AsyncClient) -> None:
    response = await client.get(f"{API}/neighborhoods", params=INDIRANAGAR)
    assert response.status_code == 200

    rows = response.json()
    assert rows[0]["name"] == "Indiranagar"
    assert rows[0]["distance_km"] == pytest.approx(0.0, abs=1e-6)
    distances = [row["distance_km"] for row in rows]
    assert distances == sorted(distances)


async def test_categories_include_counts(client: AsyncClient) -> None:
    response = await client.get(f"{API}/categories")
    assert response.status_code == 200

    rows = response.json()
    assert len(rows) == 6
    assert [row["sort_order"] for row in rows] == [1, 2, 3, 4, 5, 6]

    baked = next(row for row in rows if row["name"] == "Baked Goods")
    assert baked["department"] == "food"
    assert baked["item_count"] == 1
    assert baked["image_url"] == "http://test/media/products/sourdough-loaf.jpg"

    crafts = (await client.get(f"{API}/categories", params={"department": "craft"})).json()
    assert {row["name"] for row in crafts} == {
        "Candles & Soaps",
        "Ceramics",
        "Textiles & Bags",
    }


async def test_items_pagination_is_stable(client: AsyncClient) -> None:
    response = await client.get(f"{API}/items", params={"page": 1, "limit": 2})
    assert response.status_code == 200
    body = response.json()

    assert body["meta"] == {"page": 1, "limit": 2, "total": 5, "pages": 3}
    assert [item["id"] for item in body["data"]] == ["item-mug", "item-tote"]

    page_two = (await client.get(f"{API}/items", params={"page": 2, "limit": 2})).json()
    assert [item["id"] for item in page_two["data"]] == ["item-sourdough", "item-candle"]


async def test_items_filter_by_category_and_department(client: AsyncClient) -> None:
    by_category = (await client.get(f"{API}/items", params={"category": "Ceramics"})).json()
    assert [item["id"] for item in by_category["data"]] == ["item-mug"]

    by_department = (await client.get(f"{API}/items", params={"department": "craft"})).json()
    assert {item["id"] for item in by_department["data"]} == {
        "item-mug",
        "item-candle",
        "item-tote",
    }


async def test_items_filter_by_pickup_and_delivery(client: AsyncClient) -> None:
    pickup = (await client.get(f"{API}/items", params={"pickup_today": "false"})).json()
    assert [item["id"] for item in pickup["data"]] == ["item-candle"]

    delivery = (await client.get(f"{API}/items", params={"delivery": "true"})).json()
    assert delivery["meta"]["total"] == 5


async def test_items_search_and_price_sort(client: AsyncClient) -> None:
    search = (await client.get(f"{API}/items", params={"q": "sourdough"})).json()
    assert [item["id"] for item in search["data"]] == ["item-sourdough"]

    ascending = (await client.get(f"{API}/items", params={"sort": "price_asc"})).json()
    assert [item["price_inr"] for item in ascending["data"]] == [240, 320, 420, 550, 650]

    descending = (await client.get(f"{API}/items", params={"sort": "price_desc"})).json()
    assert [item["price_inr"] for item in descending["data"]] == [650, 550, 420, 320, 240]


async def test_items_radius_filter_uses_vendor_coordinates(client: AsyncClient) -> None:
    response = await client.get(f"{API}/items", params={"area": "Indiranagar", "radius_km": 0.7})
    assert response.status_code == 200

    body = response.json()
    ids = {item["id"] for item in body["data"]}
    assert ids == {"item-sourdough", "item-tote"}
    assert all(item["distance_km"] <= 0.7 for item in body["data"])


async def test_item_detail_includes_vendor_and_distance(client: AsyncClient) -> None:
    response = await client.get(f"{API}/items/item-sourdough", params={"area": "Indiranagar"})
    assert response.status_code == 200

    item = response.json()
    assert item["title"] == "Country Sourdough Loaf"
    assert item["vendor_name"] == "Hearth & Crumb"
    assert item["category_name"] == "Baked Goods"
    assert item["price_inr"] == 320
    assert item["image_url"] == "http://test/media/products/sourdough-loaf.jpg"
    assert item["distance_km"] == pytest.approx(0.667, abs=0.01)

    assert (await client.get(f"{API}/items/missing")).status_code == 404


async def test_item_reviews_empty_but_available(client: AsyncClient) -> None:
    response = await client.get(f"{API}/items/item-sourdough/reviews")
    assert response.status_code == 200
    assert response.json()["meta"]["total"] == 0

    assert (await client.get(f"{API}/items/missing/reviews")).status_code == 404


async def test_vendors_list_and_department_filter(client: AsyncClient) -> None:
    response = await client.get(f"{API}/vendors", params={"area": "Indiranagar"})
    assert response.status_code == 200
    body = response.json()
    assert body["meta"]["total"] == 4
    assert body["data"][0]["name"] == "Clay & Kiln"

    food = (await client.get(f"{API}/vendors", params={"department": "food"})).json()
    assert {vendor["id"] for vendor in food["data"]} == {
        "vendor-clay",
        "vendor-hearth",
        "vendor-pantry",
    }


async def test_vendor_detail_and_items(client: AsyncClient) -> None:
    response = await client.get(f"{API}/vendors/vendor-hearth", params={"area": "Indiranagar"})
    assert response.status_code == 200

    vendor = response.json()
    assert vendor["owner_name"] == "Ananya Rao"
    assert vendor["verified"] is True
    assert vendor["distance_km"] == pytest.approx(0.62, abs=0.05)

    items = (
        await client.get(f"{API}/vendors/vendor-hearth/items", params={"area": "Indiranagar"})
    ).json()
    assert {item["id"] for item in items["data"]} == {"item-sourdough", "item-tote"}

    assert (await client.get(f"{API}/vendors/missing")).status_code == 404
    assert (await client.get(f"{API}/vendors/missing/items")).status_code == 404


async def test_services_and_slots(client: AsyncClient) -> None:
    response = await client.get(f"{API}/services", params={"area": "Indiranagar"})
    assert response.status_code == 200

    body = response.json()
    assert body["meta"]["total"] == 1
    service = body["data"][0]
    assert service["id"] == "service-pottery"
    assert service["vendor_name"] == "Clay & Kiln"
    assert service["price_inr"] == 850
    assert service["distance_km"] == pytest.approx(0.88, abs=0.05)

    slots = await client.get(
        f"{API}/services/service-pottery/slots",
        params={"from": "2000-01-01T00:00:00Z"},
    )
    assert slots.status_code == 200
    slot_rows = slots.json()
    assert len(slot_rows) == 3
    assert all(slot["slots_left"] == 3 for slot in slot_rows)

    detail = await client.get(f"{API}/services/service-pottery")
    assert detail.status_code == 200
    detail_body = detail.json()
    assert detail_body["title"] == "Weekend Pottery Workshop"
    assert len(detail_body["slots"]) <= 3

    assert (await client.get(f"{API}/services/missing")).status_code == 404
    assert (await client.get(f"{API}/services/missing/slots")).status_code == 404


@pytest.mark.parametrize(
    ("params"),
    [
        {"sort": "bogus"},
        {"limit": 101},
        {"lat": 91},
        {"lng": 181},
        {"radius_km": -1},
    ],
)
async def test_query_validation(client: AsyncClient, params: dict[str, str | int | float]) -> None:
    response = await client.get(f"{API}/items", params=params)
    assert response.status_code == 422


async def test_openapi_documents_catalog(client: AsyncClient) -> None:
    response = await client.get("/openapi.json")
    assert response.status_code == 200

    paths = response.json()["paths"]
    for path in (
        "/api/v1/items",
        "/api/v1/items/{item_id}",
        "/api/v1/vendors",
        "/api/v1/services",
        "/api/v1/neighborhoods",
        "/api/v1/categories",
    ):
        assert path in paths
