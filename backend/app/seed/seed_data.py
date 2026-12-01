"""Catalog content ported from the Flutter app's AppState seed lists."""

from decimal import Decimal

NEIGHBORHOODS = [
    {
        "id": "hood-indiranagar",
        "city": "Bengaluru",
        "name": "Indiranagar",
        "pincode": "560038",
        "lat": Decimal("12.9784"),
        "lng": Decimal("77.6408"),
    },
    {
        "id": "hood-koramangala",
        "city": "Bengaluru",
        "name": "Koramangala",
        "pincode": "560034",
        "lat": Decimal("12.9352"),
        "lng": Decimal("77.6245"),
    },
    {
        "id": "hood-jayanagar",
        "city": "Bengaluru",
        "name": "Jayanagar",
        "pincode": "560011",
        "lat": Decimal("12.9250"),
        "lng": Decimal("77.5938"),
    },
    {
        "id": "hood-hsr-layout",
        "city": "Bengaluru",
        "name": "HSR Layout",
        "pincode": "560102",
        "lat": Decimal("12.9121"),
        "lng": Decimal("77.6446"),
    },
    {
        "id": "hood-malleshwaram",
        "city": "Bengaluru",
        "name": "Malleshwaram",
        "pincode": "560003",
        "lat": Decimal("13.0055"),
        "lng": Decimal("77.5692"),
    },
]

CATEGORIES = [
    {
        "id": "baked-goods",
        "name": "Baked Goods",
        "department": "food",
        "image_url": "/media/products/sourdough-loaf.jpg",
        "sort_order": 1,
    },
    {
        "id": "ceramics",
        "name": "Ceramics",
        "department": "craft",
        "image_url": "/media/products/stoneware-mug.jpg",
        "sort_order": 2,
    },
    {
        "id": "jams-pantry",
        "name": "Jams & Pantry",
        "department": "food",
        "image_url": "/media/products/berry-fig-jam.jpg",
        "sort_order": 3,
    },
    {
        "id": "candles-soaps",
        "name": "Candles & Soaps",
        "department": "craft",
        "image_url": "/media/products/beeswax-candle.jpg",
        "sort_order": 4,
    },
    {
        "id": "textiles-bags",
        "name": "Textiles & Bags",
        "department": "craft",
        "image_url": "/media/products/linen-tote.jpg",
        "sort_order": 5,
    },
    {
        "id": "home-meals",
        "name": "Home Meals",
        "department": "food",
        "image_url": "/media/products/home-cooked-meal.jpg",
        "sort_order": 6,
    },
]

VENDORS = [
    {
        "id": "vendor-hearth",
        "name": "Hearth & Crumb",
        "owner_name": "Ananya Rao",
        "tagline": "Home Baker & Pantry",
        "bio": (
            "Small-batch sourdough, seasonal fruit preserves, and weekend bakes made fresh "
            "in Indiranagar, Bengaluru."
        ),
        "area": "Indiranagar",
        "pincode": "560038",
        "lat": Decimal("12.9840"),
        "lng": Decimal("77.6430"),
        "delivery_range_km": Decimal("5.00"),
        "rating": Decimal("4.90"),
        "review_count": 142,
        "verified": True,
        "avatar_url": "/media/avatars/elena-morales.jpg",
        "kitchen_info": (
            "FSSAI Reg #21224089001421 · Naturally fermented bakes · Pickup 3–6 PM daily."
        ),
        "shop_open": True,
        "upi_id": "hearthcrumb@okaxis",
    },
    {
        "id": "vendor-clay",
        "name": "Clay & Kiln",
        "owner_name": "Karthik Hegde",
        "tagline": "Stoneware & Ceramics Studio",
        "bio": (
            "Wheel-thrown stoneware mugs, bowls, and weekend beginner pottery workshops in "
            "Indiranagar & Koramangala."
        ),
        "area": "Indiranagar",
        "pincode": "560038",
        "lat": Decimal("12.9820"),
        "lng": Decimal("77.6480"),
        "delivery_range_km": Decimal("10.00"),
        "rating": Decimal("5.00"),
        "review_count": 89,
        "verified": True,
        "avatar_url": "/media/avatars/elena-morales.jpg",
        "kitchen_info": "Food-safe lead-free glazes · Electric kiln fired at 1220°C.",
        "shop_open": True,
        "upi_id": "claykiln@okaxis",
    },
    {
        "id": "vendor-pantry",
        "name": "Indira Pantry",
        "owner_name": "Lakshmi Rao",
        "tagline": "Small-Batch Preserves",
        "bio": "Hand-cooked berry jams, pickles, and chutneys without artificial preservatives.",
        "area": "Indiranagar",
        "pincode": "560038",
        "lat": Decimal("12.9750"),
        "lng": Decimal("77.6480"),
        "delivery_range_km": Decimal("5.00"),
        "rating": Decimal("4.80"),
        "review_count": 64,
        "verified": True,
        "avatar_url": "/media/avatars/elena-morales.jpg",
        "kitchen_info": "FSSAI Certified Home Kitchen · Glass-jar zero-plastic packaging.",
        "shop_open": True,
        "upi_id": "indirapantry@okaxis",
    },
    {
        "id": "vendor-meadow",
        "name": "Meadow Apiary",
        "owner_name": "Rohan Kulkarni",
        "tagline": "Raw Honey & Beeswax Crafts",
        "bio": (
            "Hand-poured pure beeswax pillar candles and raw multiflora honey from Karnataka farms."
        ),
        "area": "Indiranagar",
        "pincode": "560038",
        "lat": Decimal("12.9700"),
        "lng": Decimal("77.6400"),
        "delivery_range_km": Decimal("10.00"),
        "rating": Decimal("4.90"),
        "review_count": 51,
        "verified": True,
        "avatar_url": "/media/avatars/elena-morales.jpg",
        "kitchen_info": "100% pure cotton wicks · Zero paraffin or synthetic fragrance.",
        "shop_open": True,
        "upi_id": "meadowapiary@okaxis",
    },
]

ITEMS = [
    {
        "id": "item-sourdough",
        "vendor_id": "vendor-hearth",
        "category_id": "baked-goods",
        "title": "Country Sourdough Loaf",
        "department": "food",
        "price_inr": 320,
        "stock": 6,
        "weight_or_spec": "900g whole loaf",
        "description": (
            "Naturally leavened 24-hour fermented country loaf baked in a cast-iron Dutch "
            "oven. Crisp caramelized crust with an open, tangy crumb."
        ),
        "ingredients_or_care": (
            "Organic unbleached bread flour, stone-ground whole wheat, filtered water, sea salt."
        ),
        "image_url": "/media/products/sourdough-loaf.jpg",
        "pickup_today": True,
        "delivery_available": True,
        "delivery_fee_inr": 40,
        "pickup_window": "Ready today 3–6 PM at 100 Feet Rd, Indiranagar.",
        "status": "active",
        "rating": Decimal("4.90"),
        "review_count": 34,
    },
    {
        "id": "item-mug",
        "vendor_id": "vendor-clay",
        "category_id": "ceramics",
        "title": "Speckled Stoneware Mug",
        "department": "craft",
        "price_inr": 650,
        "stock": 4,
        "weight_or_spec": "12 oz · Natural clay glaze",
        "description": (
            "Hand-thrown speckled stoneware mug finished with a satin food-safe oatmeal "
            "glaze. Microwave and dishwasher safe."
        ),
        "ingredients_or_care": (
            "High-fired stoneware clay, lead-free mineral glaze. Hand wash recommended."
        ),
        "image_url": "/media/products/stoneware-mug.jpg",
        "pickup_today": True,
        "delivery_available": True,
        "delivery_fee_inr": 40,
        "pickup_window": "Ready today 3–6 PM at 100 Feet Rd, Indiranagar.",
        "status": "active",
        "rating": Decimal("5.00"),
        "review_count": 22,
    },
    {
        "id": "item-jam",
        "vendor_id": "vendor-pantry",
        "category_id": "jams-pantry",
        "title": "Berry & Fig Jam",
        "department": "food",
        "price_inr": 240,
        "stock": 9,
        "weight_or_spec": "250g glass jar",
        "description": (
            "Slow-simmered Mahabaleshwar strawberries and fresh figs with organic cane sugar "
            "and lemon zest."
        ),
        "ingredients_or_care": "Strawberries, fresh figs, raw cane sugar, lemon juice, chia seeds.",
        "image_url": "/media/products/berry-fig-jam.jpg",
        "pickup_today": True,
        "delivery_available": True,
        "delivery_fee_inr": 40,
        "pickup_window": "Ready today 3–6 PM at 100 Feet Rd, Indiranagar.",
        "status": "active",
        "rating": Decimal("4.80"),
        "review_count": 19,
    },
    {
        "id": "item-candle",
        "vendor_id": "vendor-meadow",
        "category_id": "candles-soaps",
        "title": "Beeswax Candle",
        "department": "craft",
        "price_inr": 420,
        "stock": 8,
        "weight_or_spec": "Unscented · 30 hr burn",
        "description": (
            "Hand-poured 100% pure golden beeswax pillar candle with a braided cotton wick "
            "and subtle natural honey aroma."
        ),
        "ingredients_or_care": "Pure filtered Karnataka beeswax, braided unbleached cotton wick.",
        "image_url": "/media/products/beeswax-candle.jpg",
        "pickup_today": False,
        "delivery_available": True,
        "delivery_fee_inr": 40,
        "pickup_window": "Ready today 3–6 PM at 100 Feet Rd, Indiranagar.",
        "status": "active",
        "rating": Decimal("4.90"),
        "review_count": 27,
    },
    {
        "id": "item-tote",
        "vendor_id": "vendor-hearth",
        "category_id": "textiles-bags",
        "title": "Linen Bread Tote",
        "department": "craft",
        "price_inr": 550,
        "stock": 5,
        "weight_or_spec": "Washable · Heavyweight linen",
        "description": (
            "Hand-stitched breathable linen drawstring bag tailored to keep artisan loaves "
            "fresh on the counter."
        ),
        "ingredients_or_care": "100% unbleached European flax linen. Cold wash and line dry.",
        "image_url": "/media/products/linen-tote.jpg",
        "pickup_today": True,
        "delivery_available": True,
        "delivery_fee_inr": 40,
        "pickup_window": "Ready today 3–6 PM at 100 Feet Rd, Indiranagar.",
        "status": "active",
        "rating": Decimal("5.00"),
        "review_count": 15,
    },
]

SERVICES = [
    {
        "id": "service-pottery",
        "vendor_id": "vendor-clay",
        "title": "Weekend Pottery Workshop",
        "area": "Indiranagar",
        "lat": Decimal("12.9820"),
        "lng": Decimal("77.6480"),
        "range_km": Decimal("5.00"),
        "price_inr": 850,
        "home_visit_extra_inr": 150,
        "duration_label": "2-hour guided session",
        "included_details": (
            "Hands-on wheel-throwing session for beginners. Includes stoneware clay, apron, "
            "glazing, and kiln firing for 2 mugs or bowls."
        ),
        "image_url": "/media/products/stoneware-mug.jpg",
        "status": "active",
        "rating": Decimal("4.90"),
        "review_count": 28,
    },
]
