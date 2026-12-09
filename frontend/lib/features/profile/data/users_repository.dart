import '../../../core/models/user_model.dart';
import '../../../core/network/api_client.dart';

class UsersRepository {
  final ApiClient _api;

  const UsersRepository(this._api);

  Future<AppUser> getMe() async {
    final data = await _api.get<Map<String, dynamic>>('/users/me');
    return AppUser.fromJson(data);
  }

  Future<AppUser> updateMe({
    String? fullName,
    String? avatarUrl,
    String? city,
    String? role,
    String? carModel,
    String? carPlate,
    String? carColor,
  }) async {
    final payload = <String, dynamic>{
      if (fullName != null) 'full_name': fullName.trim(),
      'avatar_url': ?avatarUrl,
      if (city != null) 'city': city.trim(),
      'role': ?role,
      if (carModel != null) 'car_model': carModel.trim(),
      if (carPlate != null) 'car_plate': carPlate.trim(),
      if (carColor != null) 'car_color': carColor.trim(),
    };
    final data = await _api.patch<Map<String, dynamic>>(
      '/users/me',
      data: payload,
    );
    return AppUser.fromJson(data);
  }

  Future<AppUser> getUserById(String userId) async {
    final data = await _api.get<Map<String, dynamic>>('/users/$userId');
    return AppUser.fromJson(data);
  }

  Future<List<AppUser>> listUsers({
    String? search,
    String? role,
    String? status,
    int limit = 20,
    int offset = 0,
  }) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/users',
      query: {
        'search': search,
        'role': role,
        'status': status,
        'limit': limit,
        'offset': offset,
      },
    );
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(AppUser.fromJson)
        .toList();
  }
}
