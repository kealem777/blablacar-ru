import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/models/trip_model.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step1_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_trip_details_screen.dart';

/// Screen: "Мои заказы" (My Orders)
/// Allows the driver to view active and completed trips,
/// inspect passenger requests, and open trip details.
class DriverMyOrdersScreen extends ConsumerStatefulWidget {
  final bool showSavedToast;
  final bool showBottomNav;
  final bool isEmptyState;
  final TripCreationDraft? draft;

  const DriverMyOrdersScreen({
    super.key,
    this.showSavedToast = false,
    this.showBottomNav = true,
    this.isEmptyState = false,
    this.draft,
  });

  @override
  ConsumerState<DriverMyOrdersScreen> createState() =>
      _DriverMyOrdersScreenState();
}

class _DriverMyOrdersScreenState extends ConsumerState<DriverMyOrdersScreen> {
  int _selectedTab = 0; // 0: Активные, 1: Завершенные, 2: Отмененные
  late bool _showToast;

  @override
  void initState() {
    super.initState();
    _showToast = widget.showSavedToast;
  }

  TripCreationDraft _draftFromTrip(TripItem trip) {
    final dep = trip.departureAt.toLocal();
    final arr = (trip.arrivalAt ?? dep.add(const Duration(hours: 2))).toLocal();
    return TripCreationDraft(
      vehicleType: trip.isBus ? TripVehicleType.bus : TripVehicleType.car,
      departurePoint: trip.fromSettlement,
      destinationPoint: trip.toSettlement,
      intermediateStops: trip.intermediateStops,
      departureDate: dep,
      departureTime: TimeOfDay(hour: dep.hour, minute: dep.minute),
      arrivalTime: TimeOfDay(hour: arr.hour, minute: arr.minute),
      passengerSeats: trip.seatsTotal,
      basePrice: trip.priceRub.toDouble(),
      boardingMinPrice: trip.boardingMinPriceRub.toDouble(),
      allowsLuggage: trip.allowsLuggage,
      allowsPets: trip.allowsPets,
      hasChildSeat: trip.hasChildSeat,
      allowsParcel: trip.allowsParcel,
      bookingType: trip.isInstantBooking
          ? BookingApprovalType.instant
          : BookingApprovalType.standard,
    );
  }

  Future<void> _openLiveTripDetails(TripItem trip) async {
    final isCompleted =
        trip.status == 'completed' || trip.status == 'cancelled';
    final result = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => DriverTripDetailsScreen(
          draft: _draftFromTrip(trip),
          tripId: trip.id,
          tripItem: trip,
          bookedPassengersCount: (trip.seatsTotal - trip.seatsAvailable)
              .clamp(0, trip.seatsTotal),
          totalSeats: trip.seatsTotal,
          isCompleted: isCompleted,
        ),
      ),
    );
    ref.invalidate(myDriverTripsProvider);
    if (!mounted) return;
    if (result == 'cancelled') {
      setState(() {
        _selectedTab = 2;
        _showToast = false;
      });
    } else if (result == true) {
      setState(() => _showToast = true);
    }
  }

  Future<void> _openCreateTripScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const DriverCreateTripStep1Screen(),
      ),
    );
    ref.invalidate(myDriverTripsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final asyncTrips =
        widget.isEmptyState ? null : ref.watch(myDriverTripsProvider);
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

                // Scrollable Orders List or Empty State
                Expanded(
                  child: widget.isEmptyState
                      ? _buildEmptyState()
                      : asyncTrips!.when(
                          loading: () => const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF1EB74D),
                            ),
                          ),
                          error: (err, _) => Center(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    err.toString(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF61636B),
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: () =>
                                        ref.invalidate(myDriverTripsProvider),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1EB74D),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Повторить'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          data: (trips) {
                            final filtered = trips.where((t) {
                              if (_selectedTab == 0) {
                                return t.status == 'scheduled' ||
                                    t.status == 'in_progress';
                              }
                              if (_selectedTab == 1) {
                                return t.status == 'completed';
                              }
                              return t.status == 'cancelled';
                            }).toList();

                            return RefreshIndicator(
                              color: const Color(0xFF1EB74D),
                              onRefresh: () =>
                                  ref.refresh(myDriverTripsProvider.future),
                              child: filtered.isEmpty
                                  ? ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      children: [
                                        SizedBox(
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.55,
                                          child: _buildEmptyState(),
                                        ),
                                      ],
                                    )
                                  : ListView.separated(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      padding: const EdgeInsets.only(
                                        left: 16,
                                        right: 16,
                                        top: 4,
                                        bottom: 120,
                                      ),
                                      itemCount: filtered.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (_, index) =>
                                          _buildLiveDriverTripCard(
                                              filtered[index]),
                                    ),
                            );
                          },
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
          _buildSegmentTab(index: 0, label: 'Активные'),
          _buildSegmentTab(index: 1, label: 'Завершенные'),
          _buildSegmentTab(index: 2, label: 'Отмененные'),
        ],
      ),
    );
  }

  Widget _buildSegmentTab({required int index, required String label}) {
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (index == 2
                    ? const Color(0xFFEB4244)
                    : const Color(0xFF1EB74D))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF61636B),
                fontSize: 13,
                fontFamily: 'Gilroy',
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                height: 1.33,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // MARK: - Empty State ("У вас пока нет поездок")
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: widget.showBottomNav ? 74 : 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Custom vector illustration matching Figma (90x80): car + calendar + X badge
            SizedBox(
              width: 96,
              height: 84,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 6,
                    left: 14,
                    child: Icon(
                      Icons.auto_awesome,
                      size: 12,
                      color: const Color(0xFF95969C).withValues(alpha: 0.7),
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 16,
                    child: Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: const Color(0xFF95969C).withValues(alpha: 0.6),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 18,
                    child: Transform.rotate(
                      angle: 0.14,
                      child: Container(
                        width: 40,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F2F3),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF8E9096),
                            width: 1.8,
                          ),
                        ),
                        child: const Icon(
                          Icons.calendar_today_outlined,
                          size: 22,
                          color: Color(0xFF8E9096),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 14,
                    child: Container(
                      width: 52,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F2F3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.directions_car_outlined,
                        size: 46,
                        color: Color(0xFF8E9096),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    right: 12,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF8E9096),
                          width: 1.8,
                        ),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Color(0xFF8E9096),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'У вас пока нет поездок',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 17,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.29,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Создайте поездку, чтобы пассажиры могли найти ваш маршрут',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _openCreateTripScreen,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1EB74D),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Создать заказ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveDriverTripCard(TripItem trip) {
    final booked =
        (trip.seatsTotal - trip.seatsAvailable).clamp(0, trip.seatsTotal);
    final isCancelled = trip.status == 'cancelled';
    return _buildOrderCard(
      orderNumber: trip.id.substring(0, 4).toUpperCase(),
      badgeText: trip.status == 'completed'
          ? 'Завершен'
          : (isCancelled ? 'Отменена' : null),
      isCancelled: isCancelled,
      startAddress: trip.fromSettlement,
      endAddress: trip.toSettlement,
      arrivalTime: 'Прибытие ~${trip.arrivalTimeLabel}',
      tags: [
        _OrderTag(
          icon: Icons.person_outline_rounded,
          label: 'Свободно ${trip.seatsAvailable} из ${trip.seatsTotal}',
        ),
        if (trip.allowsPets)
          const _OrderTag(icon: Icons.pets_rounded, label: 'С животными'),
        if (trip.hasChildSeat)
          const _OrderTag(
              icon: Icons.child_care_rounded, label: 'Дет. кресло'),
      ],
      responsesCount: booked,
      dateTimeLabel: '${trip.dateLabel}, ${trip.departureTimeLabel}',
      priceLabel: '${trip.priceRub} ₽',
      onTap: () => _openLiveTripDetails(trip),
    );
  }

  // MARK: - Generic Order Card Builder
  Widget _buildOrderCard({
    required String orderNumber,
    String? badgeText,
    bool isCancelled = false,
    required String startAddress,
    required String endAddress,
    String? arrivalTime,
    String? parcelLabel,
    String? driverFoundLabel,
    int responsesCount = 0,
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
            color: isCancelled
                ? const Color(0xFFEB4244).withValues(alpha: 0.45)
                : const Color(0xFFE4E5E6),
            width: isCancelled ? 1.5 : 1,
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
                  if (badgeText != null && badgeText.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCancelled
                            ? const Color(0x1FEB4244)
                            : Colors.transparent,
                        border: Border.all(
                          color: isCancelled
                              ? const Color(0xFFEB4244)
                              : const Color(0xFF1EB74D),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          color: isCancelled
                              ? const Color(0xFFEB4244)
                              : const Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight:
                              isCancelled ? FontWeight.w600 : FontWeight.w400,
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

                  // Responses Avatar Stack ("3 отклика") if present
                  if (responsesCount > 0) ...[
                    Row(
                      children: [
                        SizedBox(
                          width: responsesCount > 2 ? 68 : 48,
                          height: 28,
                          child: Stack(
                            children: [
                              Positioned(
                                left: 0,
                                child: _buildMiniAvatar(
                                  bgColor: const Color(0xFFD6E4FF),
                                  iconColor: const Color(0xFF2B4C7E),
                                ),
                              ),
                              if (responsesCount >= 2)
                                Positioned(
                                  left: 20,
                                  child: _buildMiniAvatar(
                                    bgColor: const Color(0xFFFFE4D6),
                                    iconColor: const Color(0xFF7E422B),
                                  ),
                                ),
                              if (responsesCount > 2)
                                Positioned(
                                  left: 40,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFE4E5E6),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      '+${responsesCount - 2}',
                                      style: const TextStyle(
                                        color: Color(0xFF0C0C0C),
                                        fontSize: 13,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w500,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatResponsesCount(responsesCount),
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

  Widget _buildMiniAvatar({
    required Color bgColor,
    required Color iconColor,
  }) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Icon(Icons.person, size: 16, color: iconColor),
    );
  }

  String _formatResponsesCount(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return '$count отклик';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count отклика';
    }
    return '$count откликов';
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
            icon: Icons.inventory_2_rounded,
            label: 'Мои заказы',
            isActive: true,
          ),

          // 3. Center Floating Action Button (48x48 rounded square, borderRadius 12)
          GestureDetector(
            onTap: _openCreateTripScreen,
            child: Container(
              width: 48,
              height: 48,
              decoration: ShapeDecoration(
                color: const Color(0xFF1EB74D),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(
                    width: 3,
                    strokeAlign: BorderSide.strokeAlignOutside,
                    color: Color(0xFFF1F2F3),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 24,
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
          color: isActive ? const Color(0xFF0C0C0C) : const Color(0x7F0C0C0C),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isActive ? const Color(0xFF0C0C0C) : const Color(0x7F0C0C0C),
            fontSize: 10,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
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
