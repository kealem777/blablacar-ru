import '../../../core/network/api_client.dart';

class VehicleRecord {
  const VehicleRecord({
    required this.id,
    required this.brand,
    required this.model,
    required this.vehicleType,
    required this.plateNumber,
    this.color,
    required this.seatsCount,
    this.photoUrl,
    this.stsDocumentUrl,
    this.isVerified = false,
  });

  final String id;
  final String brand;
  final String model;
  final String vehicleType;
  final String plateNumber;
  final String? color;
  final int seatsCount;
  final String? photoUrl;
  final String? stsDocumentUrl;
  final bool isVerified;

  String get fullName => '$brand $model'.trim();

  factory VehicleRecord.fromJson(Map<String, dynamic> json) {
    return VehicleRecord(
      id: (json['id'] ?? '').toString(),
      brand: (json['brand'] ?? '').toString(),
      model: (json['model'] ?? '').toString(),
      vehicleType: (json['vehicle_type'] ?? 'car').toString(),
      plateNumber: (json['plate_number'] ?? '').toString(),
      color: json['color']?.toString(),
      seatsCount: (json['seats_count'] as num?)?.toInt() ?? 4,
      photoUrl: json['photo_url']?.toString(),
      stsDocumentUrl: json['sts_document_url']?.toString(),
      isVerified: json['is_verified'] == true,
    );
  }
}

class SavedRouteRecord {
  const SavedRouteRecord({
    required this.id,
    required this.title,
    required this.fromSettlement,
    required this.toSettlement,
    this.createdAt,
  });

  final String id;
  final String title;
  final String fromSettlement;
  final String toSettlement;
  final DateTime? createdAt;

  factory SavedRouteRecord.fromJson(Map<String, dynamic> json) {
    return SavedRouteRecord(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      fromSettlement: (json['from_settlement'] ?? '').toString(),
      toSettlement: (json['to_settlement'] ?? '').toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class ComplaintRecord {
  const ComplaintRecord({
    required this.id,
    required this.category,
    required this.description,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String category;
  final String description;
  final String status;
  final DateTime? createdAt;

  String get statusLabel {
    switch (status) {
      case 'in_review':
        return 'На проверке';
      case 'resolved':
        return 'Решено';
      default:
        return 'Открыта';
    }
  }

  factory ComplaintRecord.fromJson(Map<String, dynamic> json) {
    return ComplaintRecord(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}

class NotificationPrefs {
  const NotificationPrefs({
    this.pushEnabled = true,
    this.bookingsEnabled = true,
    this.chatEnabled = true,
    this.paymentsEnabled = true,
    this.promoEnabled = false,
  });

  final bool pushEnabled;
  final bool bookingsEnabled;
  final bool chatEnabled;
  final bool paymentsEnabled;
  final bool promoEnabled;

  NotificationPrefs copyWith({
    bool? pushEnabled,
    bool? bookingsEnabled,
    bool? chatEnabled,
    bool? paymentsEnabled,
    bool? promoEnabled,
  }) {
    return NotificationPrefs(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      bookingsEnabled: bookingsEnabled ?? this.bookingsEnabled,
      chatEnabled: chatEnabled ?? this.chatEnabled,
      paymentsEnabled: paymentsEnabled ?? this.paymentsEnabled,
      promoEnabled: promoEnabled ?? this.promoEnabled,
    );
  }

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) {
    return NotificationPrefs(
      pushEnabled: json['push_enabled'] != false,
      bookingsEnabled: json['bookings_enabled'] != false,
      chatEnabled: json['chat_enabled'] != false,
      paymentsEnabled: json['payments_enabled'] != false,
      promoEnabled: json['promo_enabled'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'push_enabled': pushEnabled,
        'bookings_enabled': bookingsEnabled,
        'chat_enabled': chatEnabled,
        'payments_enabled': paymentsEnabled,
        'promo_enabled': promoEnabled,
        'website': '',
      };
}

class PaymentMethodRecord {
  const PaymentMethodRecord({
    required this.id,
    required this.provider,
    required this.methodType,
    this.cardBrand,
    this.cardLast4,
    this.expiryMmYy,
    this.isDefault = false,
  });

  final String id;
  final String provider;
  final String methodType;
  final String? cardBrand;
  final String? cardLast4;
  final String? expiryMmYy;
  final bool isDefault;

  bool get isSbp => methodType == 'sbp';

  String get displayLabel {
    if (isSbp) return 'СБП (Система быстрых платежей)';
    final brand = (cardBrand?.isNotEmpty == true) ? cardBrand! : 'Карта';
    final last4 = cardLast4 ?? '0000';
    return '$brand •••• $last4';
  }

  factory PaymentMethodRecord.fromJson(Map<String, dynamic> json) {
    return PaymentMethodRecord(
      id: (json['id'] ?? '').toString(),
      provider: (json['provider'] ?? 'yookassa').toString(),
      methodType: (json['method_type'] ?? 'card').toString(),
      cardBrand: json['card_brand']?.toString(),
      cardLast4: json['card_last4']?.toString(),
      expiryMmYy: json['expiry_mm_yy']?.toString(),
      isDefault: json['is_default'] == true,
    );
  }
}

class ProfileExtrasRepository {
  ProfileExtrasRepository(this._api);

  final ApiClient _api;

  Future<List<VehicleRecord>> listVehicles() async {
    final data = await _api.get<Map<String, dynamic>>('/vehicles');
    final raw = (data['vehicles'] as List?) ?? const [];
    return raw.map((e) => VehicleRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<VehicleRecord> createVehicle({
    required String brand,
    required String model,
    String vehicleType = 'car',
    required String plateNumber,
    String? color,
    int seatsCount = 4,
    String? photoUrl,
    String? stsDocumentUrl,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/vehicles',
      data: {
        'brand': brand,
        'model': model,
        'vehicle_type': vehicleType,
        'plate_number': plateNumber,
        if (color != null && color.trim().isNotEmpty) 'color': color.trim(),
        'seats_count': seatsCount,
        if (photoUrl != null && photoUrl.isNotEmpty) 'photo_url': photoUrl,
        if (stsDocumentUrl != null && stsDocumentUrl.isNotEmpty) 'sts_document_url': stsDocumentUrl,
        'website': '',
      },
    );
    return VehicleRecord.fromJson(Map<String, dynamic>.from(data['vehicle'] as Map));
  }

  Future<VehicleRecord> updateVehicle({
    required String id,
    String? brand,
    String? model,
    String? vehicleType,
    String? plateNumber,
    String? color,
    int? seatsCount,
    String? photoUrl,
    String? stsDocumentUrl,
  }) async {
    final data = await _api.patch<Map<String, dynamic>>(
      '/vehicles/$id',
      data: {
        'brand': ?brand,
        'model': ?model,
        'vehicle_type': ?vehicleType,
        'plate_number': ?plateNumber,
        'color': ?color,
        'seats_count': ?seatsCount,
        'photo_url': ?photoUrl,
        'sts_document_url': ?stsDocumentUrl,
        'website': '',
      },
    );
    return VehicleRecord.fromJson(Map<String, dynamic>.from(data['vehicle'] as Map));
  }

  Future<void> deleteVehicle(String id) async {
    await _api.delete<Map<String, dynamic>>('/vehicles/$id', data: {'website': ''});
  }

  Future<List<SavedRouteRecord>> listSavedRoutes() async {
    final data = await _api.get<Map<String, dynamic>>('/saved-routes');
    final raw = (data['routes'] as List?) ?? const [];
    return raw.map((e) => SavedRouteRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<SavedRouteRecord> createSavedRoute({
    required String title,
    required String fromSettlement,
    required String toSettlement,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/saved-routes',
      data: {
        'title': title,
        'from_settlement': fromSettlement,
        'to_settlement': toSettlement,
        'website': '',
      },
    );
    return SavedRouteRecord.fromJson(Map<String, dynamic>.from(data['route'] as Map));
  }

  Future<void> deleteSavedRoute(String id) async {
    await _api.delete<Map<String, dynamic>>('/saved-routes/$id', data: {'website': ''});
  }

  Future<List<ComplaintRecord>> listComplaints() async {
    final data = await _api.get<Map<String, dynamic>>('/complaints');
    final raw = (data['complaints'] as List?) ?? const [];
    return raw.map((e) => ComplaintRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ComplaintRecord> createComplaint({
    required String category,
    required String description,
    String? tripId,
    String? targetUserId,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/complaints',
      data: {
        'category': category,
        'description': description,
        'trip_id': ?tripId,
        'target_user_id': ?targetUserId,
        'website': '',
      },
    );
    return ComplaintRecord.fromJson(Map<String, dynamic>.from(data['complaint'] as Map));
  }

  Future<NotificationPrefs> getNotificationPreferences() async {
    final data = await _api.get<Map<String, dynamic>>('/notifications/preferences');
    return NotificationPrefs.fromJson(Map<String, dynamic>.from(data['preferences'] as Map));
  }

  Future<NotificationPrefs> updateNotificationPreferences(NotificationPrefs prefs) async {
    final data = await _api.put<Map<String, dynamic>>(
      '/notifications/preferences',
      data: prefs.toJson(),
    );
    return NotificationPrefs.fromJson(Map<String, dynamic>.from(data['preferences'] as Map));
  }

  Future<List<PaymentMethodRecord>> listPaymentMethods() async {
    final data = await _api.get<Map<String, dynamic>>('/payment-methods');
    final raw = (data['payment_methods'] as List?) ?? const [];
    return raw.map((e) => PaymentMethodRecord.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  /// Передаёт в API только последние 4 цифры (card_last4) и срок действия;
  /// полный номер карты никогда не покидает устройство.
  Future<PaymentMethodRecord> createCardPaymentMethod({
    required String rawCardNumber,
    required String expiryMmYy,
    String provider = 'yookassa',
    String? cardBrand,
    bool isDefault = true,
  }) async {
    final digits = rawCardNumber.replaceAll(RegExp(r'\D'), '');
    final last4 = digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    final detectedBrand = cardBrand ?? _detectCardBrand(digits);

    final data = await _api.post<Map<String, dynamic>>(
      '/payment-methods',
      data: {
        'provider': provider,
        'method_type': 'card',
        'card_brand': detectedBrand,
        'card_last4': last4,
        'expiry_mm_yy': expiryMmYy.trim(),
        'is_default': isDefault,
        'website': '',
      },
    );
    return PaymentMethodRecord.fromJson(
      Map<String, dynamic>.from(data['payment_method'] as Map),
    );
  }

  Future<PaymentMethodRecord> createSbpPaymentMethod({bool isDefault = false}) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/payment-methods',
      data: {
        'provider': 'sbp',
        'method_type': 'sbp',
        'card_brand': 'СБП',
        'is_default': isDefault,
        'website': '',
      },
    );
    return PaymentMethodRecord.fromJson(
      Map<String, dynamic>.from(data['payment_method'] as Map),
    );
  }

  Future<PaymentMethodRecord> setDefaultPaymentMethod(String id) async {
    final data = await _api.patch<Map<String, dynamic>>(
      '/payment-methods/$id/default',
      data: {'website': ''},
    );
    return PaymentMethodRecord.fromJson(
      Map<String, dynamic>.from(data['payment_method'] as Map),
    );
  }

  Future<void> deletePaymentMethod(String id) async {
    await _api.delete<Map<String, dynamic>>('/payment-methods/$id', data: {'website': ''});
  }

  static String _detectCardBrand(String digits) {
    if (digits.startsWith('2')) return 'МИР';
    if (digits.startsWith('4')) return 'Visa';
    if (digits.startsWith('5')) return 'MasterCard';
    return 'Карта';
  }
}
