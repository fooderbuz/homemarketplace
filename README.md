# Stitch Handmade Marketplace

Homemade food & handmade crafts marketplace. The repository holds the original
Stitch design exports and the Flutter mobile app that implements them.

## Layout

```
stitch_handmade_marketplace_app/
├── stitch/       # Stitch design exports (17 screens, HTML/CSS/JS) + wireframe system
├── mobile_app/   # Flutter mobile app (all 17 screens wired into one app)
├── skills/       # Agent workflow skills
├── .env          # Local secrets (not committed)
└── README.md
```

## Stitch designs

`stitch/` contains one folder per screen, each with a `code.html` export:

| Screen | Folder |
| --- | --- |
| Splash | `stitch/splash_screen/` |
| Login | `stitch/login/` |
| Location & Area Selection | `stitch/location_area_selection/` |
| Local Items Feed | `stitch/local_items_feed/` |
| Categories Discovery | `stitch/categories_discovery/` |
| Item Details | `stitch/item_details/` |
| Service Details | `stitch/service_details/` |
| Shopping Cart | `stitch/shopping_cart/` |
| Payment Options | `stitch/payment_options/` |
| Delivery Status | `stitch/delivery_status/` |
| User Profile | `stitch/user_profile/` |
| Vendor Profile | `stitch/vendor_profile/` |
| Vendor Onboarding | `stitch/vendor_onboarding/` |
| Vendor Admin Dashboard | `stitch/vendor_admin_dashboard/` |
| Add Homemade Product | `stitch/add_homemade_product/` |
| Marketplace Admin Panel | `stitch/marketplace_admin_panel/` |
| Seller Pricing Plans | `stitch/seller_pricing_plans/` |

Design tokens and component rules live in
`stitch/homemade_wireframe_system.md`.

## Mobile app

See [`mobile_app/README.md`](mobile_app/README.md) for the screen map and how to
run the app.

The app supports role-aware sign-up and navigation: buyers, vendors, and the
demo admin see only the routes valid for their account. New vendor accounts go
through onboarding and a pending-approval screen before the dashboard unlocks.

```bash
cd mobile_app
flutter pub get
flutter run
```
