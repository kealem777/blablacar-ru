import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../trips/presentation/passenger_trip_details_screen.dart';
import '../../trips/presentation/passenger_trips_screen.dart';

enum PassengerOrderFilter {
  all('Все'),
  created('Созданные'),
  active('Активные'),
  completed('Завершенные');

  final String label;
  const PassengerOrderFilter(this.label);
}

enum PassengerOrderStatus {
  created, // Созданный пассажиром заказ, ожидает откликов водителей
  active, // Место забронировано / Посылка забронирована
  completed, // Завершен
}

class PassengerOrderItem {
  final String id;
  final String orderNumber;
  final PassengerOrderStatus status;
  final String statusLabel;
  final String startPoint;
  final String endPoint;
  final List<String> stops;
  final String? arrivalTimeLabel;
  final String dateLabel;
  final int price;
  final int seatsCount;
  final bool allowLuggage;
  final bool allowPets;
  final bool allowChildSeat;
  final bool isParcel;
  final String? parcelSize;
  final bool driverFound;
  final String? driverName;
  final double? driverRating;
  final String? driverAvatarUrl;
  final int responsesCount;

  const PassengerOrderItem({
    required this.id,
    required this.orderNumber,
    required this.status,
    required this.statusLabel,
    required this.startPoint,
    required this.endPoint,
    this.stops = const [],
    this.arrivalTimeLabel,
    required this.dateLabel,
    required this.price,
    this.seatsCount = 1,
    this.allowLuggage = false,
    this.allowPets = false,
    this.allowChildSeat = false,
    this.isParcel = false,
    this.parcelSize,
    this.driverFound = false,
    this.driverName,
    this.driverRating,
    this.driverAvatarUrl,
    this.responsesCount = 0,
  });

  static const List<PassengerOrderItem> mockOrders = [
    PassengerOrderItem(
      id: 'ord_1',
      orderNumber: '1231',
      status: PassengerOrderStatus.active,
      statusLabel: 'Место забронировано',
      startPoint: 'Улица Солнечная, дом 12',
      endPoint: 'Улица Лунная, дом 5',
      arrivalTimeLabel: 'Прибытие ~18:00',
      dateLabel: '16 мая, 12:00–15:00',
      price: 600,
      seatsCount: 1,
      allowPets: true,
      allowChildSeat: true,
    ),
    PassengerOrderItem(
      id: 'ord_2',
      orderNumber: '1231',
      status: PassengerOrderStatus.active,
      statusLabel: 'Посылка забронирована',
      startPoint: 'Улица Берёзовая, дом 10',
      endPoint: 'Улица Тихая, дом 7',
      dateLabel: '16 мая, 12:00–15:00',
      price: 600,
      isParcel: true,
      parcelSize: 'S',
      driverFound: true,
      driverName: 'Виктор О.',
      driverRating: 5.0,
    ),
    PassengerOrderItem(
      id: 'ord_3',
      orderNumber: '1231',
      status: PassengerOrderStatus.completed,
      statusLabel: 'Завершен',
      startPoint: 'Улица Звёздная, дом 8',
      endPoint: 'Улица Радужная, дом 3',
      arrivalTimeLabel: 'Прибытие ~18:00',
      dateLabel: '16 мая, 12:00–15:00',
      price: 600,
      seatsCount: 1,
      allowPets: true,
      allowChildSeat: true,
    ),
  ];
}

/// Tab: "Мои заказы" (Passenger My Orders — Spec 6)
class PassengerMyOrdersScreen extends ConsumerStatefulWidget {
  final List<PassengerOrderItem>? initialOrders;
  final VoidCallback? onCreateOrderTap;
  final ValueChanged<PassengerOrderItem>? onOrderTap;

  const PassengerMyOrdersScreen({
    super.key,
    this.initialOrders,
    this.onCreateOrderTap,
    this.onOrderTap,
  });

  @override
  ConsumerState<PassengerMyOrdersScreen> createState() =>
      _PassengerMyOrdersScreenState();
}

class _PassengerMyOrdersScreenState
    extends ConsumerState<PassengerMyOrdersScreen> {
  PassengerOrderFilter _selectedFilter = PassengerOrderFilter.all;
  String? _payingBookingId;

  List<BookingItem> _filterLiveBookings(List<BookingItem> list) {
    switch (_selectedFilter) {
      case PassengerOrderFilter.all:
        return list;
      case PassengerOrderFilter.created:
        return list.where((b) => b.status == 'pending').toList();
      case PassengerOrderFilter.active:
        return list
            .where((b) =>
                (b.status == 'pending' || b.status == 'confirmed') &&
                b.tripStatus != 'completed')
            .toList();
      case PassengerOrderFilter.completed:
        return list
            .where((b) =>
                b.tripStatus == 'completed' ||
                b.status == 'cancelled' ||
                b.status == 'rejected')
            .toList();
    }
  }

  List<PassengerOrderItem> _filterStaticOrders(List<PassengerOrderItem> orders) {
    switch (_selectedFilter) {
      case PassengerOrderFilter.all:
        return orders;
      case PassengerOrderFilter.created:
        return orders
            .where((o) => o.status == PassengerOrderStatus.created)
            .toList();
      case PassengerOrderFilter.active:
        return orders
            .where((o) => o.status == PassengerOrderStatus.active)
            .toList();
      case PassengerOrderFilter.completed:
        return orders
            .where((o) => o.status == PassengerOrderStatus.completed)
            .toList();
    }
  }

  Future<void> _payBooking(BookingItem booking) async {
    if (_payingBookingId != null) return;
    setState(() => _payingBookingId = booking.id);
    try {
      await ref.read(bookingsRepositoryProvider).payBooking(booking.id);
      ref.invalidate(myBookingsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Оплачено'),
          backgroundColor: Color(0xFF1EB74D),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    } finally {
      if (mounted) setState(() => _payingBookingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final staticOrders = widget.initialOrders;
    final asyncBookings =
        staticOrders == null ? ref.watch(myBookingsProvider) : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header: "Мои заказы"
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
                ),
              ),
              child: const Text(
                'Мои заказы',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 20,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.20,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Filter chips: Все / Созданные / Активные / Завершенные
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: PassengerOrderFilter.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final filter = PassengerOrderFilter.values[index];
                  final isSelected = filter == _selectedFilter;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilter = filter),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1EB74D)
                              : const Color(0xFFE4E5E6),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        filter.label,
                        style: TextStyle(
                          color: const Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                          height: 1.38,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Body: Empty state or orders list
            Expanded(
              child: staticOrders != null
                  ? (_filterStaticOrders(staticOrders).isEmpty
                      ? _buildEmptyState(context)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(0, 14, 0, 100),
                          itemCount: _filterStaticOrders(staticOrders).length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (_, index) => _buildOrderCard(
                            _filterStaticOrders(staticOrders)[index],
                          ),
                        ))
                  : asyncBookings!.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1EB74D),
                        ),
                      ),
                      error: (err, _) => Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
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
                                    ref.invalidate(myBookingsProvider),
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
                      data: (bookings) {
                        final visible = _filterLiveBookings(bookings);
                        return RefreshIndicator(
                          color: const Color(0xFF1EB74D),
                          onRefresh: () => ref.refresh(myBookingsProvider.future),
                          child: visible.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              0.55,
                                      child: _buildEmptyState(context),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics(),
                                  ),
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 14, 16, 100),
                                  itemCount: visible.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (_, index) =>
                                      _buildLiveBookingCard(visible[index]),
                                ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _EmptyOrdersIllustrationPainter(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'У вас пока нет заказов',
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
              'Создайте заказ — водители смогут откликнуться',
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
            ElevatedButton.icon(
              onPressed: widget.onCreateOrderTap ??
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Переход к созданию заказа'),
                        backgroundColor: Color(0xFF1EB74D),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'Создать заказ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w600,
                  height: 1.38,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1EB74D),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveBookingCard(BookingItem booking) {
    final dep = booking.departureAt?.toLocal();
    final dateStr = dep != null
        ? '${dep.day.toString().padLeft(2, '0')}.${dep.month.toString().padLeft(2, '0')}, '
            '${dep.hour.toString().padLeft(2, '0')}:${dep.minute.toString().padLeft(2, '0')}'
        : '—';
    final statusColor = booking.status == 'confirmed'
        ? const Color(0xFF1EB74D)
        : booking.isCancelled
            ? const Color(0xFFEB4244)
            : const Color(0xFFF59E0B);
    final payColor =
        booking.isPaid ? const Color(0xFF1EB74D) : const Color(0xFFF59E0B);
    final isBus = booking.vehicleType == 'bus';
    final vehicleName = (isBus &&
            (booking.carModel == null ||
                booking.carModel!.toLowerCase().contains('camry')))
        ? 'Solaris StarLiner'
        : (booking.carModel ?? (isBus ? 'Solaris StarLiner' : 'Легковой автомобиль'));
    final vehiclePlate =
        (isBus && (booking.carPlate == null || booking.carPlate!.contains('7777')))
            ? '7841HX-7'
            : (booking.carPlate ?? '—');

    return GestureDetector(
      onTap: () {
        final offer = PassengerTripOffer(
          id: booking.tripId,
          driverName: booking.driverName ?? 'Водитель',
          driverRating: booking.driverRatingAvg,
          driverReviewsCount: booking.driverReviewsCount,
          driverRatingDisplay: booking.driverRatingDisplay,
          driverTripsCount: 0,
          startPoint: booking.fromSettlement ?? 'Отправление',
          endPoint: booking.toSettlement ?? 'Прибытие',
          departureLabel: dateStr,
          arrivalLabel: 'Уточняется в пути',
          availableSeats: booking.seatsCount,
          totalSeats: booking.seatsCount,
          totalPrice: (booking.priceRub ?? 0).toDouble(),
          isBus: isBus,
          vehicleName: vehicleName,
          vehiclePlate: vehiclePlate,
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PassengerTripDetailsScreen(
              trip: offer,
              initialBooking: booking,
              isBooked: true,
              isCompleted: booking.tripStatus == 'completed',
              useRedCancelOutline: true,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      booking.statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: payColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    booking.paymentStatusLabel,
                    style: TextStyle(
                      color: payColor,
                      fontSize: 12,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildRoutePoint(
              filled: true,
              address: booking.fromSettlement ?? 'Пункт отправления',
            ),
            SizedBox(
              width: 10,
              height: 14,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  2,
                  (_) => Container(
                    width: 1.5,
                    height: 3,
                    color: const Color(0xFFCACBCE),
                  ),
                ),
              ),
            ),
            _buildRoutePoint(
              filled: false,
              address: booking.toSettlement ?? 'Пункт назначения',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.person_rounded,
                    size: 16, color: Color(0xFF61636B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${booking.driverName ?? 'Водитель'} • ${booking.driverRatingDisplay}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF61636B),
                      fontSize: 13,
                      fontFamily: 'Gilroy',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE4E5E6)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          isBus
                              ? Icons.directions_bus_rounded
                              : Icons.directions_car_rounded,
                          size: 14,
                          color: const Color(0xFF1EB74D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isBus ? 'Автобус' : 'Авто',
                          style: const TextStyle(
                            color: Color(0xFF61636B),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.calendar_today_rounded,
                            size: 14, color: Color(0xFF95969C)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '$dateStr • ${booking.isParcelOnly ? 'Посылка ${booking.parcelSize ?? 'S'}' : '${booking.seatsCount} ${_pluralSeats(booking.seatsCount)}'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${booking.totalPriceRub} ₽',
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 18,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (booking.canPay) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: _payingBookingId == booking.id
                      ? null
                      : () => _payBooking(booking),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1EB74D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _payingBookingId == booking.id
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Оплатить ${booking.totalPriceRub} ₽',
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(PassengerOrderItem order) {
    return GestureDetector(
      onTap: () {
        if (widget.onOrderTap != null) {
          widget.onOrderTap!(order);
          return;
        }
        final offer = PassengerTripOffer(
          driverName: order.driverName ?? 'Виктор О.',
          driverRating: order.driverRating ?? 5.0,
          driverRatingDisplay: '5 звезд, нет отзывов',
          driverTripsCount: 127,
          distanceKm: 3.2,
          startPoint: order.startPoint,
          endPoint: order.endPoint,
          stops: order.stops.isEmpty
              ? const ['Улица Ленина, дом 5', 'Улица Пушкина, дом 10']
              : order.stops,
          departureLabel: order.dateLabel,
          arrivalLabel: order.arrivalTimeLabel ?? 'Прибытие ~18:00',
          availableSeats: order.seatsCount,
          totalSeats: 3,
          totalPrice: order.price.toDouble(),
          allowsLuggage: order.allowLuggage,
          allowsPets: order.allowPets,
          hasChildSeat: order.allowChildSeat,
          parcelSizes: order.isParcel ? [order.parcelSize ?? 'S'] : const ['S', 'M'],
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PassengerTripDetailsScreen(
              trip: offer,
              isBooked: true,
              isCompleted: order.status == PassengerOrderStatus.completed,
              useRedCancelOutline: true,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top header: Заказ №1231 + Status pill
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Заказ №${order.orderNumber}',
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                      height: 1.33,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFF1EB74D),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      order.statusLabel,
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

            // Body
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route points
                  _buildRoutePoint(
                    filled: true,
                    address: order.startPoint,
                  ),
                  SizedBox(
                    width: 10,
                    height: 14,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        2,
                        (_) => Container(
                          width: 1.5,
                          height: 3,
                          color: const Color(0xFFCACBCE),
                        ),
                      ),
                    ),
                  ),
                  _buildRoutePoint(
                    filled: false,
                    address: order.endPoint,
                  ),

                  // Arrival time (for seat orders)
                  if (order.arrivalTimeLabel != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: Color(0xFF95969C),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          order.arrivalTimeLabel!,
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
                  ],

                  // Options chips
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      if (order.isParcel)
                        _buildOptionItem(
                          Icons.inventory_2_rounded,
                          'Посылка ${order.parcelSize ?? 'S'}',
                        )
                      else
                        _buildOptionItem(
                          Icons.person_rounded,
                          '${order.seatsCount} ${_pluralSeats(order.seatsCount)}',
                        ),
                      if (order.allowLuggage)
                        _buildOptionItem(Icons.work_rounded, 'С багажом'),
                      if (order.allowPets)
                        _buildOptionItem(Icons.pets_rounded, 'С животными'),
                      if (order.allowChildSeat)
                        _buildOptionItem(
                          Icons.child_care_rounded,
                          'Дет. кресло',
                        ),
                    ],
                  ),

                  // Driver found badge row (when driver accepted / assigned)
                  if (order.driverFound) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE4E5E6),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            size: 16,
                            color: Color(0xFF61636B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Найден водитель',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Date & price footer box
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFFE4E5E6),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: Color(0xFF95969C),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              order.dateLabel,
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
                          '${order.price} ₽',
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

  Widget _buildRoutePoint({required bool filled, required String address}) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: filled ? const Color(0xFF0C0C0C) : Colors.transparent,
            border: filled
                ? null
                : Border.all(color: const Color(0xFF0C0C0C), width: 2),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            address,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: const Color(0xFF95969C)),
        const SizedBox(width: 4),
        Text(
          label,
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
  }

  String _pluralSeats(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'место';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'места';
    }
    return 'мест';
  }
}

/// Line-art illustration: car + calendar + X badge + sparkles
class _EmptyOrdersIllustrationPainter extends CustomPainter {
  const _EmptyOrdersIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillSoft = Paint()
      ..color = const Color(0xFFE4E5E6)
      ..style = PaintingStyle.fill;

    // Calendar behind car (slightly tilted right)
    canvas.save();
    canvas.translate(52, 34);
    canvas.rotate(0.14);
    final calRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-16, -15, 32, 30),
      const Radius.circular(5),
    );
    canvas.drawRRect(calRect, fillWhite);
    canvas.drawRRect(calRect, stroke);
    canvas.drawLine(const Offset(-16, -7), const Offset(16, -7), stroke);
    canvas.drawLine(const Offset(-8, -19), const Offset(-8, -12), stroke);
    canvas.drawLine(const Offset(8, -19), const Offset(8, -12), stroke);
    for (int r = 0; r < 2; r++) {
      for (int c = 0; c < 3; c++) {
        canvas.drawCircle(
          Offset(-8.0 + c * 8.0, -1.0 + r * 6.0),
          1.3,
          fillSoft,
        );
      }
    }
    canvas.restore();

    // Front car body
    final carRoof = Path()
      ..moveTo(18, 49)
      ..lineTo(23, 39)
      ..quadraticBezierTo(25, 36, 30, 36)
      ..lineTo(44, 36)
      ..quadraticBezierTo(49, 36, 51, 39)
      ..lineTo(56, 49)
      ..close();
    canvas.drawPath(carRoof, fillWhite);
    canvas.drawPath(carRoof, stroke);

    final carBody = RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 49, 46, 15),
      const Radius.circular(4),
    );
    canvas.drawRRect(carBody, fillWhite);
    canvas.drawRRect(carBody, stroke);

    // Headlights & grille
    canvas.drawCircle(const Offset(21, 56), 2.5, fillSoft);
    canvas.drawCircle(const Offset(53, 56), 2.5, fillSoft);
    canvas.drawLine(const Offset(29, 57), const Offset(45, 57), stroke);

    // Tires
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 64, 8, 5),
        const Radius.circular(2),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(48, 64, 8, 5),
        const Radius.circular(2),
      ),
      stroke,
    );

    // Circle X badge (bottom-right)
    const badgeCenter = Offset(66, 53);
    canvas.drawCircle(badgeCenter, 11.5, fillWhite);
    canvas.drawCircle(badgeCenter, 11.5, stroke);
    canvas.drawLine(
      Offset(badgeCenter.dx - 4, badgeCenter.dy - 4),
      Offset(badgeCenter.dx + 4, badgeCenter.dy + 4),
      stroke,
    );
    canvas.drawLine(
      Offset(badgeCenter.dx + 4, badgeCenter.dy - 4),
      Offset(badgeCenter.dx - 4, badgeCenter.dy + 4),
      stroke,
    );

    // Sparkles
    _drawSparkle(canvas, const Offset(19, 17), 3.5, stroke);
    _drawSparkle(canvas, const Offset(60, 12), 5.0, stroke);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
