import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/widgets/app_media.dart';
import '../../../core/widgets/mapbox_route_map.dart';
import '../../chat/presentation/chat_conversation_screen.dart';
import '../../profile/presentation/public_user_profile_screen.dart';
import 'passenger_account_blocked_screen.dart';
import 'passenger_booking_success_screen.dart';
import 'passenger_trips_screen.dart';
import 'widgets/passenger_book_seat_sheet.dart';
import 'widgets/passenger_driver_accepted_dialog.dart';
import 'widgets/passenger_send_parcel_sheet.dart';

/// Screen: "Поездка" (Passenger Trip Details)
/// Supports both browsing mode (total price only + "Забронировать место" / "Отправить посылку")
/// and booked/paid mode (Monetization rule breakdown: Стоимость поездки, Комиссия, Оплата водителю
/// + "Оплатить" / "Отменить бронь" / "Написать водителю").
class PassengerTripDetailsScreen extends ConsumerStatefulWidget {
  final PassengerTripOffer trip;
  final BookingItem? initialBooking;
  final bool isBooked;
  final bool isCompleted;
  final int commissionAmount;
  final int? parcelDeliveryPrice;
  final int? betweenStopsFlatPrice;
  final int cancellationsIn30Days;
  final bool useRedCancelOutline;
  final VoidCallback? onBookSeatTap;
  final VoidCallback? onSendParcelTap;
  final VoidCallback? onDriverProfileTap;
  final VoidCallback? onCancelBookingTap;
  final VoidCallback? onMessageDriverTap;

  const PassengerTripDetailsScreen({
    super.key,
    required this.trip,
    this.initialBooking,
    this.isBooked = false,
    this.isCompleted = false,
    this.commissionAmount = 50,
    this.parcelDeliveryPrice,
    this.betweenStopsFlatPrice,
    this.cancellationsIn30Days = 1,
    this.useRedCancelOutline = false,
    this.onBookSeatTap,
    this.onSendParcelTap,
    this.onDriverProfileTap,
    this.onCancelBookingTap,
    this.onMessageDriverTap,
  });

  @override
  ConsumerState<PassengerTripDetailsScreen> createState() =>
      _PassengerTripDetailsScreenState();
}

class _PassengerTripDetailsScreenState
    extends ConsumerState<PassengerTripDetailsScreen> {
  bool _stopsExpanded = false;
  bool _segmentPricesExpanded = false;
  BookingItem? _activeBooking;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _activeBooking = widget.initialBooking;
  }

  List<TripSegmentPrice> get _effectiveSegmentPrices {
    if (widget.trip.segmentPrices.isNotEmpty) {
      return widget.trip.segmentPrices;
    }
    final points = [
      widget.trip.startPoint,
      ...widget.trip.stops,
      widget.trip.endPoint,
    ];
    if (points.length < 2) return const [];
    final perSegment = (widget.trip.totalPrice / (points.length - 1)).round();
    return List.generate(
      points.length - 1,
      (i) => TripSegmentPrice(
        from: points[i],
        to: points[i + 1],
        price: perSegment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Header: Back + "Поездка"
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F2F3),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: Color(0xFF0C0C0C),
                            size: 26,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Поездка',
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
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                // Scrollable Content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 185),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // Section: Маршрут
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Маршрут',
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 17,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w700,
                              height: 1.29,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildRouteCard(trip),

                        const SizedBox(height: 12),

                        // Mapbox Route Map
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: MapboxRouteMap(
                            fromCoords: trip.fromCoords,
                            toCoords: trip.toCoords,
                            fromLabel: trip.startPoint,
                            toLabel: trip.endPoint,
                            height: 190,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Info Card: Дата и время / Мест свободно / Опции
                        _buildInfoCard(trip),

                        const SizedBox(height: 20),

                        // Section: Водитель
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Водитель',
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 17,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w700,
                              height: 1.29,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildDriverCard(trip),

                        if (_activeBooking != null) ...[
                          const SizedBox(height: 12),
                          _buildBookingStatusCard(trip, _activeBooking!),
                        ],

                        const SizedBox(height: 12),

                        // Pricing Card (Monetization rule: total amount only when browsing)
                        _buildPricingCard(trip),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Sticky Bottom Action Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomActionBar(context, trip),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteCard(PassengerTripOffer trip) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // Subtle decorative road curve on the right side
          Positioned.fill(
            child: CustomPaint(
              painter: _DecorativeRoadPainter(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Start Point
                _buildRoutePointRow(
                  indicator: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C0C0C),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  label: trip.startPoint,
                ),

                if (trip.stops.isNotEmpty) ...[
                  _buildDashedConnector(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 10,
                        child: Center(
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0C0C0C),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            setState(() => _stopsExpanded = !_stopsExpanded),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFF1EB74D),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${trip.stops.length} ${_pluralStops(trip.stops.length)}',
                                style: const TextStyle(
                                  color: Color(0xFF1EB74D),
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _stopsExpanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: const Color(0xFF1EB74D),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_stopsExpanded)
                    ...trip.stops.map(
                      (stop) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDashedConnector(height: 12),
                          _buildRoutePointRow(
                            indicator: Center(
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0x7F0C0C0C),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            label: stop,
                            textColor: const Color(0xFF0C0C0C),
                            fontSize: 13,
                          ),
                        ],
                      ),
                    ),
                ],

                _buildDashedConnector(),

                // End Point
                _buildRoutePointRow(
                  indicator: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF0C0C0C),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  label: trip.endPoint,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(PassengerTripOffer trip) {
    final hasPricedOptions = trip.luggagePrice != null ||
        trip.petsPrice != null ||
        trip.childSeatPrice != null;

    return Container(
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
            children: [
              Expanded(
                child: _buildStatBox(
                  label: 'Дата и время',
                  value: trip.departureLabel,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatBox(
                  label: 'Мест свободно',
                  value: '${trip.availableSeats} из ${trip.totalSeats}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasPricedOptions) ...[
            if (trip.allowsLuggage)
              _buildPricedOptionRow(
                icon: Icons.work_rounded,
                title: 'С багажом',
                subtitle: 'Большой чемодан',
                price: trip.luggagePrice,
              ),
            if (trip.allowsPets)
              _buildPricedOptionRow(
                icon: Icons.pets_rounded,
                title: 'С животным',
                subtitle: 'В переноске или на коленях',
                price: trip.petsPrice,
              ),
            if (trip.hasChildSeat)
              _buildPricedOptionRow(
                icon: Icons.child_care_rounded,
                title: 'Детское кресло',
                subtitle: 'Детское кресло',
                price: trip.childSeatPrice,
              ),
          ] else
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (trip.allowsLuggage)
                  _buildOptionChip(Icons.work_rounded, 'С багажом'),
                if (trip.allowsPets)
                  _buildOptionChip(Icons.pets_rounded, 'С животными'),
                if (trip.hasChildSeat)
                  _buildOptionChip(Icons.child_care_rounded, 'Дет. кресло'),
                if (trip.parcelSizes.isNotEmpty)
                  _buildOptionChip(
                    Icons.inventory_2_rounded,
                    'Посылка ${trip.parcelSizes.join(', ')}',
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildPricedOptionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    int? price,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF95969C)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
          if (price != null)
            Text(
              '+$price₽',
              style: const TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w600,
                height: 1.33,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatBox({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFE4E5E6),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 13,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w600,
              height: 1.33,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard(PassengerTripOffer trip) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver Row
          GestureDetector(
            onTap: widget.onDriverProfileTap ??
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PublicUserProfileScreen(
                        userId: trip.driverId,
                        fallbackName: trip.driverName,
                        fallbackRating: trip.driverRating,
                        fallbackReviewsCount: trip.driverReviewsCount,
                        fallbackAvatarUrl: trip.driverAvatarUrl,
                        fallbackCarModel: trip.vehicleName,
                        fallbackCarPlate: trip.vehiclePlate,
                        fallbackCarColor: trip.vehicleColor,
                        fallbackCarPhotoUrl: trip.vehiclePhotoUrl,
                        isDriver: true,
                        isBus: trip.isBus,
                        routeSummary: '${trip.startPoint} → ${trip.endPoint}',
                      ),
                    ),
                  );
                },
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                AppUserAvatar(
                  name: trip.driverName,
                  size: 44,
                  avatarUrl: trip.driverAvatarUrl,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.driverName,
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFFFB800),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              trip.driverReviewsCount == 0
                                  ? (trip.driverRatingDisplay ??
                                      '5 звезд, нет отзывов')
                                  : trip.driverRating.toStringAsFixed(1),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 14,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ),
                          if (trip.driverTripsCount > 0) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                '•',
                                style: TextStyle(
                                  color: Color(0xFF95969C),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Text(
                              '${trip.driverTripsCount} ${_pluralTrips(trip.driverTripsCount)}',
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE4E5E6),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF0C0C0C),
                    size: 22,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Vehicle Photo
          AppVehiclePhoto(
            height: 165,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            photoUrl: trip.vehiclePhotoUrl,
            modelName: trip.vehicleName,
            colorLabel: trip.vehicleColor,
            isBus: trip.isBus,
          ),

          const SizedBox(height: 12),

          // Vehicle Name + License Plate
          Row(
            children: [
              Icon(
                trip.isBus
                    ? Icons.directions_bus_rounded
                    : Icons.directions_car_rounded,
                size: 16,
                color: const Color(0xFF95969C),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  (trip.vehicleColor != null && trip.vehicleColor!.trim().isNotEmpty)
                      ? '${trip.vehicleName} · ${trip.vehicleColor!.trim()}'
                      : trip.vehicleName,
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
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: const Color(0xFF0C0C0C),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  trip.vehiclePlate,
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard(PassengerTripOffer trip) {
    // Monetization Rule (Правило_монетизации.png):
    // After commission is paid (isBooked), show total, commission, and driver payout.
    if (widget.isBooked) {
      final driverPayout = trip.totalPrice.toInt();
      final commission = widget.commissionAmount;
      final grandTotal = driverPayout + commission;
      final hasParcelBreakdown =
          widget.parcelDeliveryPrice != null ||
          widget.betweenStopsFlatPrice != null;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: hasParcelBreakdown
              ? [
                  _buildBookedPriceRow('Стоимость поездки', '$driverPayout ₽'),
                  if (widget.parcelDeliveryPrice != null) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0xFFF1F2F3)),
                    const SizedBox(height: 10),
                    _buildBookedPriceRow(
                      'Стоимость перевозки посылки',
                      '${widget.parcelDeliveryPrice} ₽',
                    ),
                  ],
                  if (widget.betweenStopsFlatPrice != null) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0xFFF1F2F3)),
                    const SizedBox(height: 10),
                    _buildBookedPriceRow(
                      'Между остановками',
                      '${widget.betweenStopsFlatPrice} ₽',
                    ),
                  ],
                ]
              : [
                  _buildBookedPriceRow('Стоимость поездки', '$grandTotal ₽'),
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: Color(0xFFF1F2F3)),
                  const SizedBox(height: 10),
                  _buildBookedPriceRow('Комиссия', '$commission ₽'),
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: Color(0xFFF1F2F3)),
                  const SizedBox(height: 10),
                  _buildBookedPriceRow('Оплата водителю', '$driverPayout ₽'),
                ],
        ),
      );
    }

    final segments = _effectiveSegmentPrices;

    return Container(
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
              const Text(
                'Стоимость поездки',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
              ),
              Text(
                '${trip.totalPrice.toInt()} ₽',
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 17,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.29,
                ),
              ),
            ],
          ),
          if (trip.minBoardingPrice != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Минимальная стоимость посадки',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF61636B),
                      fontSize: 13,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.38,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${trip.minBoardingPrice} ₽',
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ],
          if (segments.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFE4E5E6)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Между остановками',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(
                    () => _segmentPricesExpanded = !_segmentPricesExpanded,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF1EB74D),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Смотреть стоимость',
                          style: TextStyle(
                            color: Color(0xFF1EB74D),
                            fontSize: 13,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w500,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _segmentPricesExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: const Color(0xFF1EB74D),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (_segmentPricesExpanded) ...[
              const SizedBox(height: 12),
              ...segments.asMap().entries.map((entry) {
                final seg = entry.value;
                final isLast = entry.key == segments.length - 1;
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : const Border(
                            bottom: BorderSide(
                              color: Color(0xFFF1F2F3),
                              width: 1,
                            ),
                          ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          '${seg.from} - ${seg.to}',
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 13,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.38,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${seg.price}₽',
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
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildBookedPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF0C0C0C),
            fontSize: 13,
            fontFamily: 'Gilroy',
            fontWeight: FontWeight.w400,
            height: 1.38,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF0C0C0C),
            fontSize: 15,
            fontFamily: 'Gilroy',
            fontWeight: FontWeight.w600,
            height: 1.33,
          ),
        ),
      ],
    );
  }

  Future<void> _handleBookSeat(PassengerTripOffer trip) async {
    final result = await showPassengerBookSeatSheet(context, trip: trip);
    if (result == null || !mounted) return;

    if (trip.id == null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PassengerBookingSuccessScreen()),
      );
      return;
    }

    setState(() => _isActionLoading = true);
    try {
      final extras = <String>[
        if (result.childSeat) 'Детское кресло',
        if (result.luggage) 'Багаж',
        if (result.pets) 'Животные',
      ];
      final routeNote = '${result.pickupPoint} → ${result.dropoffPoint}';
      final fullComment = extras.isEmpty
          ? routeNote
          : '$routeNote • Доп. услуги: ${extras.join(', ')}';

      final created = await ref.read(bookingsRepositoryProvider).createBooking(
            tripId: trip.id!,
            seatsCount: result.passengersCount,
            comment: fullComment,
          );
      if (!mounted) return;
      setState(() => _activeBooking = created);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(tripsSearchProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Бронь создана! Нажмите «Оплатить» для мгновенной оплаты'),
          backgroundColor: Color(0xFF1EB74D),
          duration: Duration(seconds: 3),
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
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _handleSendParcel(PassengerTripOffer trip) async {
    final result = await showPassengerSendParcelSheet(context, trip: trip);
    if (result == null || !mounted) return;

    if (trip.id == null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const PassengerBookingSuccessScreen(
            title: 'Посылка оформлена',
            subtitle:
                'Вы успешно оформили отправку посылки. Детали маршрута и данные водителя доступны в разделе «Мои заказы».',
            primaryButtonLabel: 'Мои заказы',
          ),
        ),
      );
      return;
    }

    setState(() => _isActionLoading = true);
    try {
      final created = await ref.read(bookingsRepositoryProvider).createBooking(
            tripId: trip.id!,
            seatsCount: 1,
            isParcelOnly: true,
            parcelSize: result.size.code,
            comment: result.comment,
          );
      if (!mounted) return;
      setState(() => _activeBooking = created);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(tripsSearchProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Заявка на посылку создана! Можно оплатить в 1 клик'),
          backgroundColor: Color(0xFF1EB74D),
          duration: Duration(seconds: 3),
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
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _handlePayBooking(BookingItem booking) async {
    if (_isActionLoading) return;
    setState(() => _isActionLoading = true);
    try {
      final paid = await ref.read(bookingsRepositoryProvider).payBooking(booking.id);
      if (!mounted) return;
      setState(() => _activeBooking = paid);
      ref.invalidate(myBookingsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Оплата прошла успешно — статус: Оплачено'),
          backgroundColor: Color(0xFF1EB74D),
          duration: Duration(seconds: 3),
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
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _handleCancelLiveBooking(
    BookingItem booking, {
    int? refundAmount,
  }) async {
    if (_isActionLoading) return;
    setState(() => _isActionLoading = true);
    try {
      final cancelled =
          await ref.read(bookingsRepositoryProvider).cancelBooking(booking.id);
      if (!mounted) return;
      setState(() => _activeBooking = cancelled);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(tripsSearchProvider);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PassengerBookingSuccessScreen.bookingCancelled(
            refundAmount: refundAmount,
          ),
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
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Widget _buildBookingStatusCard(PassengerTripOffer trip, BookingItem booking) {
    final isPaid = booking.isPaid;
    final statusColor = booking.status == 'confirmed'
        ? const Color(0xFF1EB74D)
        : (booking.status == 'rejected' || booking.status == 'cancelled')
            ? const Color(0xFFEB4244)
            : const Color(0xFFF59E0B);
    final payColor = isPaid ? const Color(0xFF1EB74D) : const Color(0xFFF59E0B);
    final amount = booking.totalPriceRub > 0
        ? booking.totalPriceRub
        : (trip.totalPrice.toInt() * booking.seatsCount);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaid ? const Color(0xFF1EB74D) : const Color(0xFFE4E5E6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Статус бронирования',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Оплата поездки',
                style: TextStyle(
                  color: Color(0xFF61636B),
                  fontSize: 14,
                  fontFamily: 'Gilroy',
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: payColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isPaid) ...[
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: Color(0xFF1EB74D),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      booking.paymentStatusLabel,
                      style: TextStyle(
                        color: payColor,
                        fontSize: 12,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (booking.canPay) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _isActionLoading ? null : () => _handlePayBooking(booking),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EB74D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isActionLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Оплатить $amount ₽',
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
    );
  }

  Widget _buildBottomActionBar(BuildContext context, PassengerTripOffer trip) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final liveBooking = _activeBooking;

    if (liveBooking != null || widget.isBooked) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(16, 16, 16, 12 + bottomInset),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: 0.92),
              Colors.white,
            ],
            stops: const [0.0, 0.25, 0.45],
          ),
        ),
        child: Row(
          children: [
            if (liveBooking == null || !liveBooking.isCancelled)
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: _isActionLoading
                        ? null
                        : (widget.onCancelBookingTap ??
                            () async {
                                if (liveBooking != null) {
                                  final refundTotal =
                                      liveBooking.totalPriceRub > 0
                                          ? liveBooking.totalPriceRub
                                          : (trip.totalPrice.toInt() *
                                              liveBooking.seatsCount);
                                  final firstConfirm =
                                      await showPassengerCancelWithLimitDialog(
                                    context,
                                    cancellationsIn30Days:
                                        widget.cancellationsIn30Days,
                                    refundAmount: refundTotal,
                                  );
                                  if (firstConfirm != true || !context.mounted) {
                                    return;
                                  }
                                  await _handleCancelLiveBooking(
                                    liveBooking,
                                    refundAmount: refundTotal,
                                  );
                                  return;
                                }
                              final refundTotal =
                                  trip.totalPrice.toInt() + widget.commissionAmount;
                              final firstConfirm =
                                  await showPassengerCancelWithLimitDialog(
                                context,
                                cancellationsIn30Days:
                                    widget.cancellationsIn30Days,
                                refundAmount:
                                    widget.useRedCancelOutline ? refundTotal : null,
                              );
                              if (firstConfirm != true || !context.mounted) return;

                              if (widget.cancellationsIn30Days >= 1) {
                                final secondConfirm =
                                    await showPassengerSecondCancelBanWarningDialog(
                                  context,
                                );
                                if (secondConfirm != true || !context.mounted) return;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const PassengerAccountBlockedScreen(),
                                  ),
                                );
                                return;
                              }

                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => PassengerBookingSuccessScreen
                                      .bookingCancelled(
                                    refundAmount: widget.useRedCancelOutline
                                        ? refundTotal
                                        : null,
                                  ),
                                ),
                              );
                            }),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: (widget.useRedCancelOutline ||
                              liveBooking != null ||
                              widget.isBooked)
                          ? const Color(0xFFEB4244)
                          : const Color(0xFF1EB74D),
                      side: BorderSide(
                        color: (widget.useRedCancelOutline ||
                                liveBooking != null ||
                                widget.isBooked)
                            ? const Color(0xFFEB4244)
                            : const Color(0xFF1EB74D),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Отменить бронь',
                      style: TextStyle(
                        color: (widget.useRedCancelOutline ||
                                liveBooking != null ||
                                widget.isBooked)
                            ? const Color(0xFFEB4244)
                            : const Color(0xFF1EB74D),
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                      ),
                    ),
                  ),
                ),
              ),
            if (!widget.isCompleted) ...[
              if (liveBooking == null || !liveBooking.isCancelled)
                const SizedBox(width: 9),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _isActionLoading
                        ? null
                        : (liveBooking != null && liveBooking.canPay
                            ? () => _handlePayBooking(liveBooking)
                            : (widget.onMessageDriverTap ??
                                () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ChatConversationScreen(
                                        peerName: trip.driverName,
                                        peerRoleLabel: 'Водитель',
                                        routeSummary:
                                            '${trip.startPoint} → ${trip.endPoint}',
                                      ),
                                    ),
                                  );
                                })),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      liveBooking != null && liveBooking.canPay
                          ? 'Оплатить'
                          : 'Написать водителю',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final hasSeats = trip.availableSeats > 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, 16, 16, 12 + bottomInset),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.92),
            Colors.white,
          ],
          stops: const [0.0, 0.25, 0.45],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 44,
            child: hasSeats
                ? ElevatedButton(
                    onPressed: _isActionLoading
                        ? null
                        : (widget.onBookSeatTap ?? () => _handleBookSeat(trip)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isActionLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Забронировать место',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.38,
                            ),
                          ),
                  )
                : OutlinedButton(
                    onPressed: null,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0xFFE4E5E6),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Мест нет',
                      style: TextStyle(
                        color: Color(0xFF95969C),
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                      ),
                    ),
                  ),
          ),
          if (trip.parcelSizes.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: _isActionLoading
                    ? null
                    : (widget.onSendParcelTap ?? () => _handleSendParcel(trip)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1EB74D),
                  side: const BorderSide(
                    color: Color(0xFF1EB74D),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Отправить посылку',
                  style: TextStyle(
                    color: Color(0xFF1EB74D),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRoutePointRow({
    required Widget indicator,
    required String label,
    Color textColor = const Color(0xFF0C0C0C),
    double fontSize = 15,
  }) {
    return Row(
      children: [
        SizedBox(width: 10, height: 10, child: indicator),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDashedConnector({double height = 14}) {
    return SizedBox(
      width: 10,
      height: height,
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
    );
  }

  Widget _buildOptionChip(IconData icon, String label) {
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

  String _pluralStops(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'остановка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'остановки';
    }
    return 'остановок';
  }

  String _pluralTrips(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'поездка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'поездки';
    }
    return 'поездок';
  }
}

class _DecorativeRoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFFF3F4F6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 34
      ..strokeCap = StrokeCap.round;

    final centerDashPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(size.width * 0.72, -10)
      ..cubicTo(
        size.width * 1.02,
        size.height * 0.25,
        size.width * 0.50,
        size.height * 0.48,
        size.width * 0.62,
        size.height + 16,
      );

    canvas.drawPath(path, roadPaint);

    // Subtle dashed road center line
    for (final metric in path.computeMetrics()) {
      double distance = 6;
      while (distance < metric.length) {
        final next = (distance + 10).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), centerDashPaint);
        distance += 20;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
