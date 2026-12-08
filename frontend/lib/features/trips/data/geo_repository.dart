import '../../../core/models/geo_place.dart';
import '../../../core/network/api_client.dart';

class GeoRepository {
  final ApiClient _api;

  const GeoRepository(this._api);

  Future<List<GeoPlace>> suggest(String query, {int limit = 7}) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    final data = await _api.get<Map<String, dynamic>>(
      '/geo/suggest',
      query: {
        'q': trimmed,
        'limit': limit,
      },
    );
    final raw = data['items'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(GeoPlace.fromJson)
        .where((p) => p.placeId.isNotEmpty)
        .toList();
  }

  Future<GeoPlace?> reverse(double lat, double lng) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/geo/reverse',
      query: {
        'lat': lat,
        'lng': lng,
      },
    );
    if (data.isEmpty) return null;
    return GeoPlace.fromJson(data);
  }
}
