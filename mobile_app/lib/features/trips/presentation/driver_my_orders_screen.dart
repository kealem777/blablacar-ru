import 'package:flutter/material.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step1_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_edit_trip_step2_screen.dart';

/// Screen: "Мои заказы" (My Orders)
/// Allows the driver to view active and completed bookings,
/// inspect parcel vs passenger orders, and open trip editing.
class DriverMyOrdersScreen extends StatefulWidget {
  final bool showSavedToast;
  final bool showBottomNav;
  final TripCreationDraft? draft;

  const DriverMyOrdersScreen({
    super.key,
    this.showSavedToast = false,
    this.showBottomNav = true,
    this.draft,
  });

  @override
  State<DriverMyOrdersScreen> createState() => _DriverMyOrdersScreenState();
}

class _DriverMyOrdersScreenState extends State<DriverMyOrdersScreen> {
  int _selectedTab = 0; // 0: Активные, 1: Завершенные
  late bool _showToast;
  late TripCreationDraft _draft;

  @override
  void initState() {
    super.initState();
    _showToast = widget.showSavedToast;
    _draft = widget.draft ??
        TripCreationDraft(
          vehicleType: TripVehicleType.car,
          departurePoint: 'Улица Солнечная, дом 12',
          destinationPoint: 'Улица Лунная, дом 5',
          intermediateStops: ['Улица Ленина, дом 5'],
          departureDate: DateTime.now(),
          departureTime: const TimeOfDay(hour: 8, minute: 0),
          arrivalTime: const TimeOfDay(hour: 18, minute: 0),
          basePrice: 600.0,
          passengerSeats: 4,
          allowsPets: true,
          hasChildSeat: true,
        );
  }

  void _openEditScreen() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DriverEditTripStep2Screen(draft: _draft),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _showToast = true;
      });
    }
  }

  void _openCreateTripScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const DriverCreateTripStep1Screen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top App Bar
                _buildHeader(),

                // Segmented Tab Switcher ("Активные" / "Завершенные")
                _buildTabSwitcher(),

                // Scrollable Orders List
                Expanded(
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 4,
                      bottom: 120, // space for bottom nav & toast
                    ),
                    children: _selectedTab == 0
                        ? _buildActiveOrderCards()
                        : _buildCompletedOrderCards(),
                  ),
                ),
              ],
            ),

            // Floating Toast: "Изменения сохранены"
            if (_showToast)
              Positioned(
                left: 16,
                right: 16,
                bottom: widget.showBottomNav ? 84 : 16,
                child: _buildSavedToast(),
              ),

            // Bottom Navigation Bar (only when shown standalone)
            if (widget.showBottomNav)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildBottomNavigationBar(),
              ),
          ],
        ),
      ),
    );
  }

  // MARK: - Header
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text(
            'Мои заказы',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 20,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w700,
              height: 1.20,
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Segmented Tab Switcher
  Widget _buildTabSwitcher() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        border: Border.all(color: const Color(0xFFC8C8C8), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Tab 1: "Активные"
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == 0
                      ? const Color(0xFF1EB74D)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    'Активные',
                    style: TextStyle(
                      color: _selectedTab == 0
                          ? Colors.white
                          : const Color(0xFF61636B),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Tab 2: "Завершенные"
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = 1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == 1
                      ? const Color(0xFF1EB74D)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    'Завершенные',
                    style: TextStyle(
                      color: _selectedTab == 1
                          ? Colors.white
                          : const Color(0xFF61636B),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Active Order Cards
  List<Widget> _buildActiveOrderCards() {
    return [
      // Card 1: Passenger Booking ("Место забронировано")
      _buildOrderCard(
        orderNumber: '1231',
        badgeText: 'Место забронировано',
        startAddress: 'Улица Солнечная, дом 12',
        endAddress: 'Улица Лунная, дом 5',
        arrivalTime: 'Прибытие ~18:00',
        tags: const [
          _OrderTag(icon: Icons.person_outline_rounded, label: '1 место'),
          _OrderTag(icon: Icons.pets_rounded, label: 'С животными'),
          _OrderTag(icon: Icons.child_care_rounded, label: 'Дет. кресло'),
        ],
        dateTimeLabel: '16 мая, 12:00–15:00',
        priceLabel: '600 ₽',
        onTap: _openEditScreen,
      ),

      const SizedBox(height: 12),

      // Card 2: Parcel Booking ("Посылка забронирована")
      _buildOrderCard(
        orderNumber: '1231',
        badgeText: 'Посылка забронирована',
        startAddress: 'Улица Берёзовая, дом 10',
        endAddress: 'Улица Тихая, дом 7',
        parcelLabel: 'Посылка S',
        driverFoundLabel: 'Найден водитель',
        dateTimeLabel: '16 мая, 12:00–15:00',
        priceLabel: '600 ₽',
        onTap: _openEditScreen,
      ),

      const SizedBox(height: 12),

      // Card 3: Additional active or completed item from mockup
      _buildOrderCard(
        orderNumber: '1231',
        badgeText: 'Завершен',
        startAddress: 'Улица Звёздная, дом 8',
        endAddress: 'Улица Радужная, дом 3',
        arrivalTime: 'Прибытие ~18:00',
        tags: const [
          _OrderTag(icon: Icons.person_outline_rounded, label: '1 место'),
          _OrderTag(icon: Icons.pets_rounded, label: 'С животными'),
          _OrderTag(icon: Icons.child_care_rounded, label: 'Дет. кресло'),
        ],
        dateTimeLabel: '16 мая, 12:00–15:00',
        priceLabel: '600 ₽',
        onTap: _openEditScreen,
      ),
    ];
  }

  // MARK: - Completed Order Cards
  List<Widget> _buildCompletedOrderCards() {
    return [
      _buildOrderCard(
        orderNumber: '1231',
        badgeText: 'Завершен',
        startAddress: 'Улица Звёздная, дом 8',
        endAddress: 'Улица Радужная, дом 3',
        arrivalTime: 'Прибытие ~18:00',
        tags: const [
          _OrderTag(icon: Icons.person_outline_rounded, label: '1 место'),
          _OrderTag(icon: Icons.pets_rounded, label: 'С животными'),
          _OrderTag(icon: Icons.child_care_rounded, label: 'Дет. кресло'),
        ],
        dateTimeLabel: '16 мая, 12:00–15:00',
        priceLabel: '600 ₽',
        onTap: _openEditScreen,
      ),
    ];
  }

  // MARK: - Generic Order Card Builder
  Widget _buildOrderCard({
    required String orderNumber,
    required String badgeText,
    required String startAddress,
    required String endAddress,
    String? arrivalTime,
    String? parcelLabel,
    String? driverFoundLabel,
    List<_OrderTag>? tags,
    required String dateTimeLabel,
    required String priceLabel,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE4E5E6),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Top Row: Order # and Status Badge
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Заказ №$orderNumber',
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                      height: 1.33,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF1EB74D),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText,
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Card Body: Route, Meta info, Bottom price row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route Points with square markers & dotted line
                  _buildRoutePoints(startAddress, endAddress),

                  const SizedBox(height: 12),

                  // Arrival Time if present
                  if (arrivalTime != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: Color(0xFF0C0C0C),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          arrivalTime,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Tags Row (e.g. 1 место, С животными, Дет. кресло)
                  if (tags != null && tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: tags.map((t) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(t.icon, size: 14, color: const Color(0xFF0C0C0C)),
                            const SizedBox(width: 4),
                            Text(
                              t.label,
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Parcel Label if present
                  if (parcelLabel != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 15,
                          color: Color(0xFF0C0C0C),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          parcelLabel,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Driver Avatar & Name if present
                  if (driverFoundLabel != null) ...[
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                            color: const Color(0xFFE4E5E6),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: const Icon(
                            Icons.person,
                            size: 18,
                            color: Color(0xFF61636B),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          driverFoundLabel,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Bottom Box: Date/Time + Price
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFE4E5E6),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 15,
                              color: Color(0xFF0C0C0C),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              dateTimeLabel,
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          priceLabel,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 20,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                            height: 1.20,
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
      ),
    );
  }

  // MARK: - Route Points Widget
  Widget _buildRoutePoints(String start, String end) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Start Point
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF0C0C0C),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                start,
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        // Vertical Dashed Dots
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Column(
            children: [
              Container(width: 2, height: 3, color: const Color(0xFF0C0C0C)),
              const SizedBox(height: 2),
              Container(width: 2, height: 3, color: const Color(0xFF0C0C0C)),
              const SizedBox(height: 2),
              Container(width: 2, height: 3, color: const Color(0xFF0C0C0C)),
            ],
          ),
        ),

        // End Point
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0C0C0C), width: 2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                end,
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // MARK: - Toast Notification: "Изменения сохранены"
  Widget _buildSavedToast() {
    return Container(
      width: double.infinity,
      height: 48,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1EB74D),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3D31C455),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Изменения сохранены',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.38,
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _showToast = false),
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 20,
            ),
            splashRadius: 18,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // MARK: - Bottom Navigation Bar
  Widget _buildBottomNavigationBar() {
    return Container(
      width: double.infinity,
      height: 74,
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        border: Border(
          top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Поездки
          _buildNavItem(
            icon: Icons.directions_car_outlined,
            label: 'Поездки',
            isActive: false,
          ),

          // 2. Мои заказы (Active)
          _buildNavItem(
            icon: Icons.assignment_outlined,
            label: 'Мои заказы',
            isActive: true,
          ),

          // 3. Center Floating Action Button
          GestureDetector(
            onTap: _openCreateTripScreen,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFF1EB74D),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x281EB74D),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),

          // 4. Чаты
          _buildNavItem(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Чаты',
            isActive: false,
          ),

          // 5. Профиль
          _buildNavItem(
            icon: Icons.person_outline_rounded,
            label: 'Профиль',
            isActive: false,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 20,
          color: isActive ? const Color(0xFF1EB74D) : const Color(0x7F0C0C0C),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? const Color(0xFF1EB74D) : const Color(0x7F0C0C0C),
            fontSize: 10,
            fontFamily: 'Inter',
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            height: 1.20,
          ),
        ),
      ],
    );
  }
}

class _OrderTag {
  final IconData icon;
  final String label;

  const _OrderTag({required this.icon, required this.label});
}
