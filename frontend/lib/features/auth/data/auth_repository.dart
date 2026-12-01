import '../../../core/models/user_model.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';

class VerifyCodeResult {
  final AppUser user;
  final bool isNewUser;

  const VerifyCodeResult({required this.user, required this.isNewUser});
}

class AuthRepository {
  final ApiClient _api;
  final TokenStorage _tokens;

  const AuthRepository(this._api, this._tokens);

  /// Нормализует телефон к формату `+7XXXXXXXXXX`.
  static String normalizePhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+7$digits';
    if (digits.length == 11 && digits.startsWith('8')) {
      return '+7${digits.substring(1)}';
    }
    if (digits.length >= 11) return '+$digits';
    return raw.trim();
  }

  /// `POST /api/v1/auth/send-code` (с антиспам honeypot-полем пустым).
  Future<void> sendCode(String rawPhone) async {
    final phone = normalizePhone(rawPhone);
    await _api.post<Map<String, dynamic>>(
      '/auth/send-code',
      auth: false,
      data: {
        'phone': phone,
        'website': '', // honeypot (пустое для легитимного клиента)
      },
    );
  }

  /// `POST /api/v1/auth/verify-code` -> сохраняет пару JWT в `TokenStorage`.
  Future<VerifyCodeResult> verifyCode({
    required String rawPhone,
    required String code,
  }) async {
    final phone = normalizePhone(rawPhone);
    final data = await _api.post<Map<String, dynamic>>(
      '/auth/verify-code',
      auth: false,
      data: {
        'phone': phone,
        'code': code.trim(),
        'website': '',
      },
    );

    final tokensMap = data['tokens'] as Map<String, dynamic>;
    await _tokens.save(
      access: tokensMap['access_token'] as String,
      refresh: tokensMap['refresh_token'] as String,
    );

    final user = AppUser.fromJson(data['user'] as Map<String, dynamic>);
    final isNewUser = data['is_new_user'] == true;
    return VerifyCodeResult(user: user, isNewUser: isNewUser);
  }

  Future<void> logout() => _tokens.clear();
}
