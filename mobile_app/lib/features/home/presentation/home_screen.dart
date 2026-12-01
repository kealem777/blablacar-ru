import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/onboarding/presentation/role_selection_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step1_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_my_orders_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _currentRole = widget.role;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: IndexedStack(
            index: _currentIndex,
            children: [
              _buildMainTab(),
              _buildMyTripsTab(),
              _buildChatsTab(),
              _buildProfileTab(),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: Color(0xFFE4E5E6),
                width: 1,
              ),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (idx) => setState(() => _currentIndex = idx),
            type: BottomNavigationBarThemeData().type ?? BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF1EB74D),
            unselectedItemColor: const Color(0xFF95969C),
            selectedFontSize: 12,
            unselectedFontSize: 12,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_rounded),
                label: 'Поездки',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.directions_car_rounded),
                label: 'Мои поездки',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                label: 'Чаты',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                label: 'Профиль',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar with Greeting & Role Switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Привет, ${widget.userName} 👋',
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: Color(0xFF1EB74D),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.selectedCity,
                        style: const TextStyle(
                          color: Color(0xFF1EB74D),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Role Toggle Chip
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE4E5E6)),
                ),
                child: Row(
                  children: [
                    _buildRoleChip(
                      UserTripRole.driver,
                      'Водитель',
                      Icons.drive_eta_rounded,
                    ),
                    _buildRoleChip(
                      UserTripRole.passenger,
                      'Пассажир',
                      Icons.airline_seat_recline_normal_rounded,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Search / Create Action Cards
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentRole == UserTripRole.driver
                      ? 'Опубликовать поездку'
                      : 'Куда вы хотите поехать?',
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),

                // From field
                _buildSearchField(
                  icon: Icons.trip_origin_rounded,
                  iconColor: const Color(0xFF1EB74D),
                  label: 'Откуда',
                  value: widget.selectedCity,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(color: Color(0xFFF1F2F3), height: 1),
                ),

                // To field
                _buildSearchField(
                  icon: Icons.location_on_rounded,
                  iconColor: Colors.redAccent,
                  label: 'Куда',
                  value: 'Пригород / Соседний город',
                ),

                const SizedBox(height: 16),

                // Submit Action Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (_currentRole == UserTripRole.driver) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const DriverCreateTripStep1Screen(),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Поиск доступных маршрутов по городу ${widget.selectedCity}',
                            ),
                            backgroundColor: const Color(0xFF1EB74D),
                          ),
                        );
                      }
                    },
                    child: Text(
                      _currentRole == UserTripRole.driver
                          ? 'Создать поездку'
                          : 'Найти поездку',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section Title: Available suburban trips
          const Text(
            'Популярные маршруты в окрестностях',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          _buildTripCard(
            from: widget.selectedCity,
            to: 'Дачный поселок Заречье',
            driverName: 'Алексей М.',
            carModel: 'Лада Ларгус (белый)',
            price: '350 ₽',
            time: 'Сегодня, 18:30',
            seatsAvailable: 3,
            rating: '4.9',
          ),
          const SizedBox(height: 10),
          _buildTripCard(
            from: widget.selectedCity,
            to: 'Районный центр',
            driverName: 'Сергей К.',
            carModel: 'ГАЗель Next (серебристый)',
            price: '280 ₽',
            time: 'Сегодня, 19:15',
            seatsAvailable: 5,
            rating: '5.0',
          ),
        ],
      ),
    );
  }

  Widget _buildRoleChip(UserTripRole role, String label, IconData icon) {
    final isSelected = _currentRole == role;
    return GestureDetector(
      onTap: () => setState(() => _currentRole = role),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1EB74D) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : const Color(0xFF767676),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF767676),
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF95969C),
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTripCard({
    required String from,
    required String to,
    required String driverName,
    required String carModel,
    required String price,
    required String time,
    required int seatsAvailable,
    required String rating,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                time,
                style: const TextStyle(
                  color: Color(0xFF1EB74D),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                price,
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$from → $to',
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF1F2F3), height: 1),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: const Color(0xFFE8F8ED),
                    child: Text(
                      driverName.substring(0, 1),
                      style: const TextStyle(
                        color: Color(0xFF1EB74D),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driverName,
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        carModel,
                        style: const TextStyle(
                          color: Color(0xFF95969C),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                  const SizedBox(width: 2),
                  Text(
                    rating,
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Осталось $seatsAvailable места',
                    style: const TextStyle(
                      color: Color(0xFF1EB74D),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMyTripsTab() {
    if (_currentRole == UserTripRole.driver) {
      return const DriverMyOrdersScreen(showBottomNav: false);
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.directions_car_outlined, size: 64, color: Color(0xFF95969C)),
          SizedBox(height: 12),
          Text(
            'У вас пока нет активных поездок',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatsTab() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Color(0xFF95969C)),
          SizedBox(height: 12),
          Text(
            'Сообщений нет',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFFE8F8ED),
                  child: Text(
                    widget.userName.isNotEmpty ? widget.userName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Color(0xFF1EB74D),
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.userName,
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.phoneNumber,
                  style: const TextStyle(
                    color: Color(0xFF95969C),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                // Spec fallback: If user has no reviews: "5 звезд, нет отзывов"
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F6F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                      SizedBox(width: 6),
                      Text(
                        '5 звезд (нет отзывов)',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
