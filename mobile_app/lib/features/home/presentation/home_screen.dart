import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/chat/presentation/chats_list_screen.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/orders/presentation/passenger_my_orders_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/driver_profile_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/passenger_profile_screen.dart';
import 'package:blablacar_ru/features/profile/presentation/profile_role_selection_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step1_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_my_orders_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/passenger_trips_screen.dart';

class HomeScreen extends StatefulWidget {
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
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late UserTripRole _currentRole;

  static const List<PassengerTripOffer> _demoCarTrips = [
    PassengerTripOffer(
      driverName: 'Виктор О.',
      driverRating: 5.0,
      driverTripsCount: 127,
      distanceKm: 3.2,
      startPoint: 'Улица Солнечная, дом 1',
      endPoint: 'Улица Лунная, дом 2',
      stops: ['Улица Ленина, дом 5', 'Улица Пушкина, дом 10'],
      departureLabel: '15 мая, 08:00',
      arrivalLabel: 'Прибытие ~18:00',
      totalPrice: 1200,
      availableSeats: 1,
      totalSeats: 3,
      badgeLabel: 'Топ',
      badgeIcon: Icons.star_rounded,
      allowsLuggage: true,
      allowsPets: true,
      hasChildSeat: true,
      parcelSizes: ['S', 'M'],
      isRegistrationOpen: true,
      showRegistrationTag: true,
    ),
    PassengerTripOffer(
      driverName: 'Алексей М.',
      driverRating: 4.8,
      driverTripsCount: 64,
      distanceKm: 5.1,
      startPoint: 'Улица Солнечная, дом 5',
      endPoint: 'Проспект Мечты, дом 12',
      departureLabel: '15 мая, 09:00',
      arrivalLabel: 'Прибытие ~18:00',
      totalPrice: 1800,
      availableSeats: 2,
      totalSeats: 4,
      allowsPets: true,
      hasChildSeat: true,
      parcelSizes: ['S', 'M', 'L'],
      vehicleName: 'Lada Largus',
      vehiclePlate: 'А123ВС-77',
    ),
  ];

  static const List<PassengerTripOffer> _demoBusTrips = [
    PassengerTripOffer(
      driverName: 'Виктор О.',
      driverRating: 4.5,
      driverTripsCount: 127,
      distanceKm: 2.4,
      startPoint: 'Улица Солнечная, дом 1',
      endPoint: 'Улица Лунная, дом 2',
      stops: ['Улица Ленина, дом 5', 'Улица Пушкина, дом 10'],
      departureLabel: '15 мая, 08:00',
      arrivalLabel: 'Прибытие ~14:30',
      totalPrice: 1200,
      availableSeats: 10,
      totalSeats: 24,
      isBus: true,
      allowsLuggage: true,
      allowsPets: true,
      parcelSizes: ['S', 'M'],
      vehicleName: 'Solaris StarLiner',
      vehiclePlate: '7841HX-7',
    ),
  ];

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
      setState(() {
        _currentRole = chosen == AppUserRole.driver
            ? UserTripRole.driver
            : UserTripRole.passenger;
      });
    }
  }

  void _onCenterPlusTap() {
    if (_currentRole == UserTripRole.driver) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const DriverCreateTripStep1Screen(),
        ),
      );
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
    final bottomInset = MediaQuery.of(context).padding.bottom;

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
                      initialCarTrips: _demoCarTrips,
                      initialBusTrips: _demoBusTrips,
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
                      userName: widget.userName,
                      isDriverMode: true,
                      onSwitchRole: _openRoleSwitcher,
                      onLogout: () {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      },
                    ),
                  )
                : PassengerProfileScreen(
                    userName: widget.userName,
                    onSwitchToDriverTap: _openRoleSwitcher,
                    onLogoutTap: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: const BoxDecoration(
            color: Color(0xFFF1F2F3),
            border: Border(
              top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
            ),
          ),
          child: SizedBox(
            height: 60,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.directions_car_rounded,
                  label: 'Поездки',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.inventory_2_rounded,
                  label: 'Мои заказы',
                ),
                // Center green "+" button matching Figma Tab Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: GestureDetector(
                    onTap: _onCenterPlusTap,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1EB74D),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.chat_bubble_rounded,
                  label: 'Чаты',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.account_circle_rounded,
                  label: 'Профиль',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;
    final color =
        isSelected ? const Color(0xFF0C0C0C) : const Color(0x7F0C0C0C);

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontFamily: 'Gilroy',
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                height: 1.20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
