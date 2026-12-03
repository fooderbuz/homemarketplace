# Homemade — Flutter Mobile App

Converted from all 17 Stitch wireframe screens in `../stitch/` into a connected Flutter mobile app styled with the **Homemade Wireframe System** (`#F5BF22` warm mustard surfaces, `#003629` deep forest green actions, `1px` `#C5C6CD` borders, `Afacad Flux`, `Instrument Sans`, and `Source Code Pro`).

## Connected Screens (All 17)

1. **Splash Screen** (`/splash`) → Get Started (`Login`) or Browse Local Makers (`Location`); signed-in users are sent to their role home
2. **Login** (`/login`) → Buyer/Vendor role selector, Email/Password or Phone +91 OTP tabs → Buyer `Location`, Vendor onboarding/pending/dashboard; Create Account → `Sign Up`; Admin Demo link
3. **Location & Area Selection** (`/location`) → Bengaluru neighborhoods & radius chips → `Local Items Feed` on launch, or back to the caller from settings
4. **Local Items Feed** (`/feed`) → Search, category/pickup chips, sort toggle, featured workshop banner (`Service Details`), 2-column item grid (`Item Details`), bottom nav
5. **Categories Discovery** (`/categories`) → All/Food/Crafts tabs, category cards filter `Local Items Feed`, nearby maker card → `Vendor Profile`
6. **Item Details** (`/item-details`) → Gallery, save toggle, Pickup/Delivery toggle, quantity stepper, Add to Cart → `Shopping Cart`
7. **Service Details** (`/service-details`) → Studio/Home Visit toggle, weekend time slots, guest stepper, Book Slot → `Shopping Cart`
8. **Shopping Cart** (`/cart`) → Maker-grouped items, quantity `+/-` & remove, live subtotal/delivery/total → `Payment Options`
9. **Payment Options** (`/payment`) → Empty-cart guard, editable delivery address, UPI / Visa / Cash on Delivery, Pay CTA → `Delivery Status`
10. **Delivery Status** (`/delivery-status`) → Live order timeline, route preview, courier message, test status toggle; vendor Track Rider returns to the vendor dashboard
11. **User Profile** (`/profile`, buyer only) → Edit profile, role badge, order/maker/active stats, links to `Delivery Status`, `Location`, `Payment Methods`, alerts, and Become a Maker (`Sign Up`)
12. **Vendor Profile** (`/vendor-profile`) → Follow/Message maker, Items / Kitchen Info / Reviews tabs, product grid → `Item Details`
13. **Vendor Onboarding** (`/vendor-onboarding`) → 3-step maker setup, delivery range slider, FSSAI upload, UPI ID → `Vendor Pending`
14. **Vendor Admin Dashboard** (`/vendor-dashboard`, approved vendors only) → Open/Paused shop toggle, live metrics, incoming orders (`Mark Ready` / `Track Rider`), product list with edit, bottom nav (`Dashboard`, `Orders`, `Products`, `Payouts`, `Store`)
15. **Add Homemade Product** (`/add-product`) → Photo picker, Food/Craft tabs, category/price/stock/range form; creates a new listing or edits an existing one
16. **Marketplace Admin Panel** (`/admin`, admin only) → Platform KPIs, Approvals / Listings / Reports tabs, live `Approve Maker` workflow, Vendors / Catalog / Zones sections
17. **Seller Pricing Plans** (`/seller-plans`) → Monthly/Yearly billing toggle, Free / Regular / Premium plan cards, select plan → `Vendor Onboarding`/`Vendor Pending`; linked from onboarding, pending, and Vendor Dashboard

### Additional role-aware screens

- **Sign Up** (`/signup`) → choose **Buyer** or **Vendor**, then buyer area selection or vendor onboarding.
- **Vendor Pending** (`/vendor-pending`) → application summary, review timeline, edit application, seller plans, sign out.
- **Payment Methods** (`/payment-methods`) → saved UPI/card/cash methods; separate from checkout.

## Role-Based Access

| Route | Guest | Buyer | Vendor pending | Vendor approved | Admin |
| --- | --- | --- | --- | --- | --- |
| splash, login, signup | ✓ | ✓ | ✓ | ✓ | ✓ |
| location, feed, categories | ✓ browse | ✓ | – | – | – |
| item/service details, vendor profile | ✓ browse | ✓ | – | – | ✓ |
| cart | ✓ | ✓ | – | – | – |
| payment, payment methods, profile | – | ✓ | – | – | – |
| vendor onboarding | – (via sign up) | ✓ via Become a Maker | ✓ edit | ✓ edit shop | – |
| vendor pending | – | – | ✓ | – | – |
| vendor dashboard, add product | – | – | – | ✓ | – |
| delivery status | – | ✓ | – | ✓ | – |
| seller plans | – | – | ✓ | ✓ | – |
| admin panel | – | – | – | – | ✓ |

The route guard lives in `lib/core/route_access.dart` and is applied in
`main.dart`. Vendor accounts stay in **pending** until an admin approves the
application; only then does the dashboard unlock. Signing out resets the
session role and clears buyer cart/saved state.


## How to Run Locally

1. **Install Flutter SDK** (Linux), if not already installed:
   ```bash
   sudo snap install flutter --classic
   flutter doctor
   ```
2. **Install dependencies**:
   ```bash
   cd /home/dhiren/PycharmProjects/mapp/homemarketplace/mobile_app
   flutter pub get
   ```
3. **Start the backend** (catalog data is loaded from the API):
   ```bash
   cd ../backend
   docker compose up -d
   ```
   The app loads neighborhoods, categories, items, vendors, services, item and
   vendor reviews, and live service slots from the backend on startup and when
   opening detail screens. If the API is unreachable, the bundled seed data
   stays in place so every screen still works offline.
   The app defaults to `http://localhost:8000` (desktop/web) and
   `http://10.0.2.2:8000` (Android emulator). Override for a physical device:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://<your-lan-ip>:8000
   ```
4. **Run the app locally for testing**:
   - On Android Emulator / connected phone:
     ```bash
     flutter run
     ```
   - In Chrome (mobile-sized preview, use port 8080 for backend CORS):
     ```bash
     flutter run -d chrome --web-port 8080
     ```
   - On Linux Desktop:
     ```bash
     flutter run -d linux
     ```
5. **Run widget tests**:
   ```bash
   flutter test
   ```
