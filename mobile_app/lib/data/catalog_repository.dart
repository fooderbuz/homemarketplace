import '../core/api_client.dart';
import '../models/marketplace_models.dart';

/// Reads read-only catalog data from the backend API.
class CatalogRepository {
  CatalogRepository(this._client);

  final ApiClient _client;

  Future<List<Neighborhood>> fetchNeighborhoods({
    String? city,
    String? q,
    double? lat,
    double? lng,
  }) async {
    final payload = await _client.get(
      '/api/v1/neighborhoods',
      query: {
        if (city != null && city.isNotEmpty) 'city': city,
        if (q != null && q.isNotEmpty) 'q': q,
        if (lat != null) 'lat': '$lat',
        if (lng != null) 'lng': '$lng',
      },
    );
    return _asList(payload).map(Neighborhood.fromJson).toList();
  }

  Future<List<CategoryInfo>> fetchCategories({
    String? department,
    String? q,
  }) async {
    final payload = await _client.get(
      '/api/v1/categories',
      query: {
        if (department != null && department.isNotEmpty)
          'department': department,
        if (q != null && q.isNotEmpty) 'q': q,
      },
    );
    return _asList(payload).map(CategoryInfo.fromJson).toList();
  }

  Future<List<MarketplaceItem>> fetchItems({
    String? area,
    String? category,
    String? department,
    String? q,
    bool? pickupToday,
    bool? delivery,
    String? sort,
    double? lat,
    double? lng,
    int page = 1,
    int limit = 100,
  }) async {
    final payload = await _client.get(
      '/api/v1/items',
      query: {
        'page': '$page',
        'limit': '$limit',
        if (area != null && area.isNotEmpty) 'area': area,
        if (category != null && category.isNotEmpty) 'category': category,
        if (department != null && department.isNotEmpty)
          'department': department,
        if (q != null && q.isNotEmpty) 'q': q,
        if (pickupToday != null) 'pickup_today': '$pickupToday',
        if (delivery != null) 'delivery': '$delivery',
        if (sort != null && sort.isNotEmpty) 'sort': sort,
        if (lat != null) 'lat': '$lat',
        if (lng != null) 'lng': '$lng',
      },
    );
    return _asDataList(payload).map(MarketplaceItem.fromJson).toList();
  }

  Future<MarketplaceItem> fetchItem(String id, {String? area}) async {
    final payload = await _client.get(
      '/api/v1/items/$id',
      query: {
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );
    return MarketplaceItem.fromJson(_asObject(payload));
  }

  Future<List<Review>> fetchItemReviews(
    String itemId, {
    int page = 1,
    int limit = 100,
  }) async {
    final payload = await _client.get(
      '/api/v1/items/$itemId/reviews',
      query: {'page': '$page', 'limit': '$limit'},
    );
    return _asDataList(payload).map(Review.fromJson).toList();
  }

  Future<List<Vendor>> fetchVendors({String? area, int limit = 100}) async {
    final payload = await _client.get(
      '/api/v1/vendors',
      query: {
        'limit': '$limit',
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );
    return _asDataList(payload).map(Vendor.fromJson).toList();
  }

  Future<Vendor> fetchVendor(String id, {String? area}) async {
    final payload = await _client.get(
      '/api/v1/vendors/$id',
      query: {
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );
    return Vendor.fromJson(_asObject(payload));
  }

  Future<List<MarketplaceItem>> fetchVendorItems(
    String vendorId, {
    String? area,
    int page = 1,
    int limit = 100,
  }) async {
    final payload = await _client.get(
      '/api/v1/vendors/$vendorId/items',
      query: {
        'page': '$page',
        'limit': '$limit',
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );
    return _asDataList(payload).map(MarketplaceItem.fromJson).toList();
  }

  Future<List<Review>> fetchVendorReviews(
    String vendorId, {
    int page = 1,
    int limit = 100,
  }) async {
    final payload = await _client.get(
      '/api/v1/vendors/$vendorId/reviews',
      query: {'page': '$page', 'limit': '$limit'},
    );
    return _asDataList(payload).map(Review.fromJson).toList();
  }

  Future<List<MarketplaceService>> fetchServices({
    String? area,
    int limit = 100,
  }) async {
    final payload = await _client.get(
      '/api/v1/services',
      query: {
        'limit': '$limit',
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );
    return _asDataList(payload).map(MarketplaceService.fromJson).toList();
  }

  Future<MarketplaceService> fetchService(String id, {String? area}) async {
    final payload = await _client.get(
      '/api/v1/services/$id',
      query: {
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );
    return MarketplaceService.fromJson(_asObject(payload));
  }

  Future<List<ServiceSlot>> fetchServiceSlots(String id) async {
    final payload = await _client.get('/api/v1/services/$id/slots');
    return _asList(payload).map(ServiceSlot.fromJson).toList();
  }

  Map<String, dynamic> _asObject(dynamic payload) {
    if (payload is Map<String, dynamic>) return payload;
    throw ApiException('Unexpected API response.');
  }

  List<Map<String, dynamic>> _asList(dynamic payload) {
    if (payload is! List) {
      throw ApiException('Unexpected API response.');
    }
    return payload.whereType<Map<String, dynamic>>().toList();
  }

  List<Map<String, dynamic>> _asDataList(dynamic payload) {
    final data = _asObject(payload)['data'];
    if (data is! List) {
      throw ApiException('Unexpected API response.');
    }
    return data.whereType<Map<String, dynamic>>().toList();
  }
}
