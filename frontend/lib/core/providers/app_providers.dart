import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_model.dart';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import '../network/api_client.dart';
import '../network/media_repository.dart';
import '../network/token_storage.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/orders/data/bookings_repository.dart';
import '../../features/profile/data/profile_extras_repository.dart';
import '../../features/profile/data/users_repository.dart';
import '../../features/trips/data/geo_repository.dart';
import '../../features/trips/data/trips_repository.dart';

// ---------------------------------------------------------------------------
// Core singletons (Storage + Dio Client + Repositories)
// ---------------------------------------------------------------------------

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokens = ref.watch(tokenStorageProvider);
  return ApiClient(tokens: tokens);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStorageProvider),
  );
});

final usersRepositoryProvider = Provider<UsersRepository>((ref) {
  return UsersRepository(ref.watch(apiClientProvider));
});

final tripsRepositoryProvider = Provider<TripsRepository>((ref) {
  return TripsRepository(ref.watch(apiClientProvider));
});

final geoRepositoryProvider = Provider<GeoRepository>((ref) {
  return GeoRepository(ref.watch(apiClientProvider));
});

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  return BookingsRepository(ref.watch(apiClientProvider));
});

final profileExtrasRepositoryProvider = Provider<ProfileExtrasRepository>((ref) {
  return ProfileExtrasRepository(ref.watch(apiClientProvider));
});

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return MediaRepository(ref.watch(apiClientProvider));
});

// ---------------------------------------------------------------------------
// Auth & Current Profile State
// ---------------------------------------------------------------------------

class AuthState {
  final AppUser? user;
  final bool isLoading;
  final bool isRestored;
  final String? errorMessage;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isRestored = false,
    this.errorMessage,
  });

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AppUser? user,
    bool clearUser = false,
    bool? isLoading,
    bool? isRestored,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isRestored: isRestored ?? this.isRestored,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    final client = ref.watch(apiClientProvider);
    client.onSessionExpired = () {
      state = const AuthState(isRestored: true);
    };
    return const AuthState();
  }

  /// Пробует восстановить сессию при старте приложения, если в secure storage есть JWT.
  Future<AppUser?> restoreSession() async {
    final tokens = ref.read(tokenStorageProvider);
    final hasTokens = await tokens.hasSession;
    if (!hasTokens) {
      state = state.copyWith(isRestored: true, isLoading: false);
      return null;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final me = await ref.read(usersRepositoryProvider).getMe();
      state = AuthState(user: me, isLoading: false, isRestored: true);
      return me;
    } catch (_) {
      await tokens.clear();
      state = const AuthState(isLoading: false, isRestored: true);
      return null;
    }
  }

  Future<void> sendCode(String phone) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await ref.read(authRepositoryProvider).sendCode(phone);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<VerifyCodeResult> verifyCode({
    required String phone,
    required String code,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await ref
          .read(authRepositoryProvider)
          .verifyCode(rawPhone: phone, code: code);
      ref.read(localAvatarBytesProvider.notifier).setBytes(null);
      state = AuthState(
        user: res.user,
        isLoading: false,
        isRestored: true,
      );
      return res;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<AppUser> updateProfile({
    String? fullName,
    String? role,
    String? city,
    String? carModel,
    String? carPlate,
    String? carColor,
    String? avatarUrl,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final updated = await ref.read(usersRepositoryProvider).updateMe(
            fullName: fullName,
            role: role,
            city: city,
            carModel: carModel,
            carPlate: carPlate,
            carColor: carColor,
            avatarUrl: avatarUrl,
          );
      state = state.copyWith(user: updated, isLoading: false);
      return updated;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> refreshProfile() async {
    try {
      final me = await ref.read(usersRepositoryProvider).getMe();
      state = state.copyWith(user: me);
    } catch (_) {}
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    ref.read(localAvatarBytesProvider.notifier).setBytes(null);
    state = const AuthState(isRestored: true);
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

// ---------------------------------------------------------------------------
// Trips Search & Bookings Providers
// ---------------------------------------------------------------------------

class TripsFilter {
  final String? from;
  final String? to;
  final String? fromPlaceId;
  final double? fromLat;
  final double? fromLng;
  final String? toPlaceId;
  final double? toLat;
  final double? toLng;
  final String? date;
  final int? seats;
  final String? vehicleType;

  const TripsFilter({
    this.from,
    this.to,
    this.fromPlaceId,
    this.fromLat,
    this.fromLng,
    this.toPlaceId,
    this.toLat,
    this.toLng,
    this.date,
    this.seats,
    this.vehicleType,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripsFilter &&
          from == other.from &&
          to == other.to &&
          fromPlaceId == other.fromPlaceId &&
          fromLat == other.fromLat &&
          fromLng == other.fromLng &&
          toPlaceId == other.toPlaceId &&
          toLat == other.toLat &&
          toLng == other.toLng &&
          date == other.date &&
          seats == other.seats &&
          vehicleType == other.vehicleType;

  @override
  int get hashCode => Object.hash(
        from,
        to,
        fromPlaceId,
        fromLat,
        fromLng,
        toPlaceId,
        toLat,
        toLng,
        date,
        seats,
        vehicleType,
      );
}

final tripsSearchProvider =
    FutureProvider.family<List<TripItem>, TripsFilter>((ref, filter) async {
  return ref.watch(tripsRepositoryProvider).searchTrips(
        from: filter.from,
        to: filter.to,
        fromPlaceId: filter.fromPlaceId,
        fromLat: filter.fromLat,
        fromLng: filter.fromLng,
        toPlaceId: filter.toPlaceId,
        toLat: filter.toLat,
        toLng: filter.toLng,
        date: filter.date,
        seats: filter.seats,
        vehicleType: filter.vehicleType,
      );
});

final myDriverTripsProvider = FutureProvider<List<TripItem>>((ref) async {
  final user = ref.watch(authControllerProvider).user;
  if (user == null) return const [];
  return ref.watch(tripsRepositoryProvider).searchTrips(driverId: user.id);
});

final myBookingsProvider = FutureProvider<List<BookingItem>>((ref) async {
  final user = ref.watch(authControllerProvider).user;
  if (user == null) return const [];
  return ref.watch(bookingsRepositoryProvider).listMyBookings();
});

final driverTripBookingsProvider =
    FutureProvider.family<List<DriverTripBookingItem>, String>(
        (ref, tripId) async {
  return ref.watch(tripsRepositoryProvider).getTripBookingsForDriver(tripId);
});

/// Хранение выбранного/снятого фото профиля в текущей сессии (Android/iOS/Web).
class LocalAvatarBytesNotifier extends Notifier<Uint8List?> {
  @override
  Uint8List? build() => null;

  void setBytes(Uint8List? bytes) => state = bytes;
}

final localAvatarBytesProvider =
    NotifierProvider<LocalAvatarBytesNotifier, Uint8List?>(
  LocalAvatarBytesNotifier.new,
);
