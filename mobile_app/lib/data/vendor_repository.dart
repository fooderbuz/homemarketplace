import '../core/api_client.dart';
import '../models/marketplace_models.dart';

/// Reads catalog vendors from the backend API.
class VendorRepository {
  VendorRepository(this._client);

  final ApiClient _client;

  Future<List<Vendor>> fetchVendors({String? area, int limit = 100}) async {
    final payload = await _client.get(
      '/api/v1/vendors',
      query: {
        'limit': '$limit',
        if (area != null && area.isNotEmpty) 'area': area,
      },
    );

    if (payload is! Map<String, dynamic> || payload['data'] is! List) {
      throw ApiException('Unexpected vendor response.');
    }

    return (payload['data'] as List)
        .whereType<Map<String, dynamic>>()
        .map(Vendor.fromJson)
        .toList();
  }
}
