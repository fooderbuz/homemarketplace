import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:homemade_app/core/api_client.dart';
import 'package:homemade_app/data/catalog_repository.dart';
import 'package:homemade_app/models/marketplace_models.dart';
import 'package:homemade_app/state/app_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> vendorJson() => {
      'id': 'vendor-hearth',
      'name': 'Hearth & Crumb',
      'owner_name': 'Ananya Rao',
      'tagline': 'Home Baker & Pantry',
      'bio': 'Small-batch sourdough from Indiranagar.',
      'area': 'Indiranagar',
      'pincode': '560038',
      'lat': 12.984,
      'lng': 77.643,
      'delivery_range_km': 5.0,
      'rating': 4.9,
      'review_count': 142,
      'verified': true,
      'avatar_url': 'http://localhost:8000/media/avatars/elena-morales.jpg',
      'kitchen_info': 'FSSAI Reg #21224089001421',
      'shop_open': true,
      'distance_km': 0.62,
    };

Map<String, dynamic> neighborhoodJson() => {
      'id': 'hood-indiranagar',
      'name': 'Indiranagar',
      'city': 'Bengaluru',
      'pincode': '560038',
      'active_makers': 14,
      'lat': 12.9784,
      'lng': 77.6408,
      'distance_km': 1.2,
    };

Map<String, dynamic> categoryJson() => {
      'id': 'cat-breads',
      'name': 'Sourdough & Breads',
      'department': 'food',
      'item_count': 8,
      'image_url': 'http://localhost:8000/media/categories/breads.jpg',
    };

Map<String, dynamic> itemJson() => {
      'id': 'item-sourdough',
      'title': 'Country Sourdough Loaf',
      'category_id': 'cat-breads',
      'category_name': 'Sourdough & Breads',
      'department': 'food',
      'vendor_id': 'vendor-hearth',
      'vendor_name': 'Hearth & Crumb',
      'distance_km': 0.62,
      'price_inr': 280,
      'rating': 4.9,
      'review_count': 42,
      'stock': 6,
      'weight_or_spec': '800 g loaf',
      'description': 'Naturally leavened and baked this morning.',
      'ingredients_or_care': 'Organic flour, water, salt.',
      'image_url': 'http://localhost:8000/media/items/sourdough.jpg',
      'pickup_today': true,
      'delivery_available': true,
      'delivery_fee_inr': 40,
      'pickup_window': 'Ready today 3-6 PM',
    };

Map<String, dynamic> serviceJson() => {
      'id': 'service-pottery',
      'title': 'Wheel Throwing Workshop',
      'vendor_id': 'vendor-clay',
      'vendor_name': 'Clay & Co',
      'area': 'Indiranagar',
      'distance_km': 1.4,
      'range_km': 5.0,
      'price_inr': 1200,
      'home_visit_extra_inr': 300,
      'rating': 4.8,
      'review_count': 18,
      'duration_label': '2 hours',
      'slots_left': 1,
      'included_details': 'Clay, tools and firing included.',
      'image_url': 'http://localhost:8000/media/services/pottery.jpg',
      'slots': [
        {
          'starts_at': '2026-12-05T15:00:00+05:30',
          'capacity': 6,
          'booked_count': 5,
          'slots_left': 1,
        },
      ],
    };

Map<String, dynamic> reviewJson() => {
      'id': 'review-1',
      'author_name': 'Meera Nair',
      'rating': 5,
      'body': 'Crisp crust and still warm at pickup.',
      'created_at': '2026-11-28T10:15:00Z',
    };

Map<String, dynamic> slotJson() => {
      'id': 'slot-pottery-1',
      'starts_at': '2026-12-05T09:30:00Z',
      'capacity': 4,
      'booked_count': 1,
      'slots_left': 3,
    };

http.Response envelope(List<Map<String, dynamic>> data) => http.Response(
      jsonEncode({
        'data': data,
        'meta': {'page': 1, 'limit': 100, 'total': data.length, 'pages': 1},
      }),
      200,
    );

http.Response listResponse(List<Map<String, dynamic>> data) =>
    http.Response(jsonEncode(data), 200);

AppState stateWithClient(http.Client client) {
  return AppState(
    catalogRepository: CatalogRepository(
      ApiClient(client: client, baseUrl: 'http://test'),
    ),
  );
}

MockClient catalogClient({bool failItems = false}) {
  return MockClient((request) async {
    switch (request.url.path) {
      case '/api/v1/neighborhoods':
        return listResponse([neighborhoodJson()]);
      case '/api/v1/categories':
        return listResponse([categoryJson()]);
      case '/api/v1/items':
        if (failItems) return http.Response('boom', 500);
        return envelope([itemJson()]);
      case '/api/v1/items/item-sourdough':
        return http.Response(jsonEncode(itemJson()), 200);
      case '/api/v1/items/item-sourdough/reviews':
        return envelope([reviewJson()]);
      case '/api/v1/services':
        return envelope([serviceJson()]);
      case '/api/v1/services/service-pottery':
        return http.Response(jsonEncode(serviceJson()), 200);
      case '/api/v1/services/service-pottery/slots':
        return listResponse([slotJson()]);
      case '/api/v1/vendors':
        return envelope([vendorJson()]);
      case '/api/v1/vendors/vendor-hearth':
        return http.Response(jsonEncode(vendorJson()), 200);
      case '/api/v1/vendors/vendor-hearth/items':
        return envelope([itemJson()]);
      case '/api/v1/vendors/vendor-hearth/reviews':
        return envelope([reviewJson()]);
      default:
        return http.Response('not found', 404);
    }
  });
}

void main() {
  test('Vendor.fromJson maps the API payload', () {
    final vendor = Vendor.fromJson(vendorJson());

    expect(vendor.id, 'vendor-hearth');
    expect(vendor.name, 'Hearth & Crumb');
    expect(vendor.ownerName, 'Ananya Rao');
    expect(vendor.tagline, 'Home Baker & Pantry');
    expect(vendor.area, 'Indiranagar');
    expect(vendor.deliveryRangeKm, 5);
    expect(vendor.rating, 4.9);
    expect(vendor.reviewCount, 142);
    expect(vendor.verified, isTrue);
    expect(vendor.distanceKm, 0.62);
    expect(
      vendor.avatarUrl,
      'http://localhost:8000/media/avatars/elena-morales.jpg',
    );
  });

  test('Vendor.fromJson tolerates nullable API fields', () {
    final vendor = Vendor.fromJson({
      'id': 'vendor-x',
      'name': 'Maker X',
      'owner_name': 'Owner',
      'tagline': null,
      'bio': null,
      'area': 'Indiranagar',
      'pincode': '560038',
      'delivery_range_km': 5.0,
      'rating': 4.5,
      'review_count': 0,
      'verified': false,
      'avatar_url': null,
      'kitchen_info': null,
      'distance_km': null,
    });

    expect(vendor.tagline, '');
    expect(vendor.bio, '');
    expect(vendor.avatarUrl, '');
    expect(vendor.kitchenInfo, '');
    expect(vendor.distanceKm, 0);
  });

  test('Neighborhood.fromJson maps the API payload', () {
    final neighborhood = Neighborhood.fromJson(neighborhoodJson());

    expect(neighborhood.id, 'hood-indiranagar');
    expect(neighborhood.city, 'Bengaluru');
    expect(neighborhood.name, 'Indiranagar');
    expect(neighborhood.pincode, '560038');
    expect(neighborhood.activeMakers, 14);
    expect(neighborhood.distanceKm, 1.2);
    expect(neighborhood.lat, 12.9784);
  });

  test('CategoryInfo.fromJson maps the API payload', () {
    final category = CategoryInfo.fromJson(categoryJson());

    expect(category.id, 'cat-breads');
    expect(category.name, 'Sourdough & Breads');
    expect(category.department, ItemDepartment.food);
    expect(category.itemCount, 8);
    expect(
      category.imageUrl,
      'http://localhost:8000/media/categories/breads.jpg',
    );
  });

  test('MarketplaceItem.fromJson maps the API payload', () {
    final item = MarketplaceItem.fromJson(itemJson());

    expect(item.id, 'item-sourdough');
    expect(item.title, 'Country Sourdough Loaf');
    expect(item.category, 'Sourdough & Breads');
    expect(item.department, ItemDepartment.food);
    expect(item.vendorId, 'vendor-hearth');
    expect(item.vendorName, 'Hearth & Crumb');
    expect(item.priceInr, 280);
    expect(item.rating, 4.9);
    expect(item.reviewCount, 42);
    expect(item.stock, 6);
    expect(item.pickupToday, isTrue);
    expect(item.deliveryFeeInr, 40);
  });

  test('MarketplaceItem.fromJson tolerates nullable API fields', () {
    final item = MarketplaceItem.fromJson({
      'id': 'item-x',
      'title': 'Item X',
      'category_name': null,
      'department': null,
      'vendor_id': 'vendor-x',
      'vendor_name': null,
      'distance_km': null,
      'price_inr': null,
      'rating': null,
      'review_count': null,
      'stock': null,
      'weight_or_spec': null,
      'description': null,
      'ingredients_or_care': null,
      'image_url': null,
      'pickup_today': null,
      'delivery_available': null,
      'delivery_fee_inr': null,
      'pickup_window': null,
    });

    expect(item.category, '');
    expect(item.department, ItemDepartment.food);
    expect(item.vendorName, '');
    expect(item.distanceKm, 0);
    expect(item.priceInr, 0);
    expect(item.imageUrl, '');
    expect(item.pickupWindow, '');
  });

  test('MarketplaceService.fromJson maps slots and slot count', () {
    final service = MarketplaceService.fromJson(serviceJson());

    expect(service.id, 'service-pottery');
    expect(service.title, 'Wheel Throwing Workshop');
    expect(service.vendorId, 'vendor-clay');
    expect(service.priceInr, 1200);
    expect(service.homeVisitExtraInr, 300);
    expect(service.rangeKm, 5);
    expect(service.slotsLeftLabel, '1 SLOTS LEFT');
    expect(service.timeSlots, hasLength(1));
    expect(service.timeSlots.single, startsWith('Sat '));
  });

  test('MarketplaceService.fromJson marks sold out list payloads', () {
    final service = MarketplaceService.fromJson({
      'id': 'service-x',
      'title': 'Service X',
      'vendor_id': 'vendor-x',
      'vendor_name': null,
      'area': null,
      'distance_km': null,
      'range_km': null,
      'price_inr': 0,
      'home_visit_extra_inr': null,
      'rating': 0,
      'review_count': 0,
      'duration_label': null,
      'slots_left': 0,
      'included_details': null,
      'image_url': null,
    });

    expect(service.slotsLeftLabel, 'SOLD OUT');
    expect(service.timeSlots, isEmpty);
    expect(service.vendorName, '');
  });

  test('Review.fromJson maps the API payload', () {
    final review = Review.fromJson(reviewJson());

    expect(review.id, 'review-1');
    expect(review.authorName, 'Meera Nair');
    expect(review.rating, 5);
    expect(review.body, 'Crisp crust and still warm at pickup.');
    expect(review.dateLabel, '28 Nov 2026');
  });

  test('ServiceSlot.fromJson builds a display label', () {
    final slot = ServiceSlot.fromJson(slotJson());

    expect(slot.id, 'slot-pottery-1');
    expect(slot.capacity, 4);
    expect(slot.bookedCount, 1);
    expect(slot.slotsLeft, 3);
    expect(slot.label, isNotEmpty);
  });

  test('loadItem and loadItemReviews populate detail caches', () async {
    final state = stateWithClient(catalogClient());

    await state.loadItem('item-sourdough');
    await state.loadItemReviews('item-sourdough');

    expect(state.itemById('item-sourdough')?.title,
        'Country Sourdough Loaf');
    expect(state.isItemLoading('item-sourdough'), isFalse);
    expect(state.itemError('item-sourdough'), isNull);
    expect(state.itemReviewsById('item-sourdough').single.authorName,
        'Meera Nair');
    expect(state.isItemReviewsLoading('item-sourdough'), isFalse);
  });

  test('loadVendorProfile loads vendor, items and reviews', () async {
    final state = stateWithClient(catalogClient());

    await state.loadVendorProfile('vendor-hearth');

    expect(state.vendorById('vendor-hearth')?.name, 'Hearth & Crumb');
    expect(state.vendorItemsById('vendor-hearth').single.title,
        'Country Sourdough Loaf');
    expect(state.vendorReviewsById('vendor-hearth').single.authorName,
        'Meera Nair');
    expect(state.isVendorLoading('vendor-hearth'), isFalse);
    expect(state.isVendorItemsLoading('vendor-hearth'), isFalse);
    expect(state.isVendorReviewsLoading('vendor-hearth'), isFalse);
    expect(state.vendorError('vendor-hearth'), isNull);
    expect(state.vendorItemsError('vendor-hearth'), isNull);
    expect(state.vendorReviewsError('vendor-hearth'), isNull);
  });

  test('loadService refreshes slots from the slots endpoint', () async {
    final state = stateWithClient(catalogClient());

    await state.loadService('service-pottery');

    final service = state.serviceById('service-pottery');
    expect(service, isNotNull);
    expect(service!.timeSlots, hasLength(1));
    expect(service.slotsLeftLabel, '3 SLOTS LEFT');
  });

  test('loadItem keeps the list fallback when the API fails', () async {
    final state = stateWithClient(
      MockClient((_) async => http.Response('boom', 500)),
    );

    await state.loadItem('item-sourdough');

    expect(state.itemError('item-sourdough'), contains('500'));
    expect(state.itemById('item-sourdough')?.title,
        'Country Sourdough Loaf');
  });

  test('loadCatalog replaces seed catalog with API data', () async {
    final state = stateWithClient(catalogClient());
    await state.loadCatalog();

    expect(state.catalogLoading, isFalse);
    expect(state.catalogLoaded, isTrue);
    expect(state.catalogError, isNull);

    expect(state.neighborhoods.single.name, 'Indiranagar');
    expect(state.categories.single.name, 'Sourdough & Breads');
    expect(state.items.single.title, 'Country Sourdough Loaf');
    expect(state.services.single.title, 'Wheel Throwing Workshop');
    expect(state.vendors.single.name, 'Hearth & Crumb');
  });

  test('loadCatalog keeps seed data for collections that fail', () async {
    final state = stateWithClient(catalogClient(failItems: true));
    final seedItemTitle = state.items.first.title;
    await state.loadCatalog();

    expect(state.catalogLoaded, isFalse);
    expect(state.itemsError, contains('500'));
    expect(state.items.first.title, seedItemTitle);

    // Other collections still load even though items failed.
    expect(state.neighborhoods.single.name, 'Indiranagar');
    expect(state.categories.single.name, 'Sourdough & Breads');
    expect(state.services.single.title, 'Wheel Throwing Workshop');
    expect(state.vendors.single.name, 'Hearth & Crumb');
  });

  test('loadCatalog does not refetch once loaded without force', () async {
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      switch (request.url.path) {
        case '/api/v1/neighborhoods':
          return listResponse([neighborhoodJson()]);
        case '/api/v1/categories':
          return listResponse([categoryJson()]);
        case '/api/v1/items':
          return envelope([itemJson()]);
        case '/api/v1/services':
          return envelope([serviceJson()]);
        case '/api/v1/vendors':
          return envelope([vendorJson()]);
        default:
          return http.Response('not found', 404);
      }
    });

    final state = stateWithClient(client);
    await state.loadCatalog();
    await state.loadCatalog();

    expect(calls, 5);
  });

  test('loadVendors keeps seed data when the API fails', () async {
    final client = MockClient((_) async => http.Response('boom', 500));

    final state = stateWithClient(client);
    final seedName = state.vendors.first.name;
    await state.loadVendors();

    expect(state.vendorsError, contains('500'));
    expect(state.vendorsLoaded, isFalse);
    expect(state.vendors.first.name, seedName);
    expect(state.vendorsLoading, isFalse);
  });

  test('loadVendors refreshes when force is true', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return envelope([vendorJson()]);
    });

    final state = stateWithClient(client);
    await state.loadVendors();
    await state.loadVendors(force: true);

    expect(calls, 2);
  });
}
