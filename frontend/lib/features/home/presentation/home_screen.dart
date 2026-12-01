import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/core/widgets/app_bottom_tab_bar.dart';
import 'package:blablacar_ru/features/chat/presentation/chats_list_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/welcome_screen.dart';
import 'package:blablacar_ru/features/orders/presentation/passenger_my_orders_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/driver_profile_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/passenger_profile_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/profile_personal_data_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/profile_role_selection_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step1_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_my_orders_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/passenger_trips_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final String userName;
  final String phoneNumber;
  final String selectedCity;
  final UserTripRole role;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.phoneNumber,
    required this.selectedCity,
    required this.role,
  });

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  late UserTripRole _currentRole;

  @override
  void initState() {
    super.initState();
    _currentRole = widget.role;
  }

  Future<void> _openRoleSwitcher() async {
    final chosen = await Navigator.of(context).push<AppUserRole>(
      MaterialPageRoute(
        builder: (_) => ProfileRoleSelectionScreen(
          initialRole: _currentRole == UserTripRole.driver
              ? AppUserRole.driver
              : AppUserRole.passenger,
        ),
      ),
    );
    if (chosen != null && mounted) {
      final newRole = chosen == AppUserRole.driver
          ? UserTripRole.driver
          : UserTripRole.passenger;
      setState(() {
        _currentRole = newRole;
      });
      try {
        await ref.read(authControllerProvider.notifier).updateProfile(
              role: newRole == UserTripRole.driver ? 'driver' : 'passenger',
            );
      } catch (_) {}
    }
  }

  Future<void> _openPersonalData(String currentName, String currentPhone, String? avatarUrl) async {
    final result = await Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => ProfilePersonalDataScreen(
          initialName: currentName,
          initialPhone: currentPhone,
          avatarUrl: avatarUrl,
        ),
      ),
    );
    if (result != null && result['name'] != null && mounted) {
      try {
        await ref.read(authControllerProvider.notifier).updateProfile(
              fullName: result['name'],
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Профиль обновлён'),
              backgroundColor: Color(0xFF1EB74D),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFEB4244),
            ),
          );
        }
      }
    }
  }

  Future<void> _handleLogout() async {
    await ref.read(authControllerProvider.notifier).logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  Future<void> _onCenterPlusTap() async {
    if (_currentRole == UserTripRole.driver) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DriverCreateTripStep1Screen(),
        ),
      );
      ref.invalidate(myDriverTripsProvider);
      ref.invalidate(tripsSearchProvider);
    } else {
      setState(() => _currentIndex = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите поездку для бронирования или отправки посылки'),
          backgroundColor: Color(0xFF1EB74D),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = _currentRole == UserTripRole.driver;
    final authUser = ref.watch(authControllerProvider).user;

    final effectiveName = authUser?.displayName ?? widget.userName;
    final effectivePhone = authUser?.phone ?? widget.phoneNumber;
    final effectiveRating = authUser?.ratingAvg ?? 5.0;
    final effectiveReviewsCount = authUser?.reviewsCount ?? 0;
    final effectiveTripsCount = authUser?.completedTripsCount ?? 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            // Tab 0: Поездки (Passenger search / Driver trips feed)
            isDriver
                ? const DriverMyOrdersScreen(showBottomNav: false)
                : const SafeArea(
                    bottom: false,
                    child: PassengerTripsScreen(
                      showBottomNav: false,
                    ),
                  ),

            // Tab 1: Мои заказы
            isDriver
                ? const DriverMyOrdersScreen(showBottomNav: false)
                : PassengerMyOrdersScreen(
                    onCreateOrderTap: () => setState(() => _currentIndex = 0),
                  ),

            // Tab 2: Чаты
            const ChatsListScreen(),

            // Tab 3: Профиль
            isDriver
                ? SafeArea(
                    bottom: false,
                    child: DriverProfileScreen(
                      userName: effectiveName,
                      rating: effectiveRating.toStringAsFixed(1).replaceAll('.', ','),
                      reviewsCount: effectiveReviewsCount,
                      tripsCount: effectiveTripsCount,
                      avatarUrl: authUser?.avatarUrl,
                      isDriverMode: true,
                      onSwitchRole: _openRoleSwitcher,
                      onPersonalDataTap: () => _openPersonalData(
                        effectiveName,
                        effectivePhone,
                        authUser?.avatarUrl,
                      ),
                      onLogout: _handleLogout,
                    ),
                  )
                : PassengerProfileScreen(
                    userName: effectiveName,
                    rating: effectiveRating,
                    reviewsCount: effectiveReviewsCount,
                    tripsCount: effectiveTripsCount,
                    avatarUrl: authUser?.avatarUrl,
                    onSwitchToDriverTap: _openRoleSwitcher,
                    onPersonalDataTap: () => _openPersonalData(
                      effectiveName,
                      effectivePhone,
                      authUser?.avatarUrl,
                    ),
                    onLogoutTap: _handleLogout,
                  ),
          ],
        ),
        bottomNavigationBar: AppBottomTabBar(
          currentIndex: _currentIndex,
          onTabSelected: (index) => setState(() => _currentIndex = index),
          onCenterPlusTap: _onCenterPlusTap,
        ),
      ),
    );
  }
}
