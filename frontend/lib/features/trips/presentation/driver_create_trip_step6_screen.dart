import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/models/geo_place.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_trip_published_screen.dart';

class DriverCreateTripStep6Screen extends ConsumerStatefulWidget {
  final TripCreationDraft draft;

  const DriverCreateTripStep6Screen({
    super.key,
    required this.draft,
  });

  @override
  ConsumerState<DriverCreateTripStep6Screen> createState() =>
      _DriverCreateTripStep6ScreenState();
}

class _DriverCreateTripStep6ScreenState
    extends ConsumerState<DriverCreateTripStep6Screen> {
  late BookingApprovalType _bookingType;
  bool _isPublishing = false;

  @override
  void initState() {
    super.initState();
    _bookingType = widget.draft.bookingType;
  }

  Future<void> _publishTripToServer() async {
    if (_isPublishing) return;
    final depPlace = widget.draft.departurePlace;
    final dstPlace = widget.draft.destinationPlace;
    if (depPlace == null || dstPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите реальные адреса маршрута из списка на Шаге 2.'),
          backgroundColor: Color(0xFFEB4244),
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);

    try {
      final baseDate = widget.draft.departureDate ??
          DateTime.now().add(const Duration(days: 1));
      final depTod = widget.draft.departureTime ??
          const TimeOfDay(hour: 9, minute: 0);
      final depAt = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        depTod.hour,
        depTod.minute,
      );
      if (depAt.isBefore(DateTime.now())) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Дата и время выезда уже прошли. Измените на Шаге 2.'),
              backgroundColor: Color(0xFFEB4244),
            ),
          );
        }
        return;
      }

      DateTime arrAt;
      if (widget.draft.arrivalTime != null) {
        final aTod = widget.draft.arrivalTime!;
        final candidate = DateTime(
          depAt.year,
          depAt.month,
          depAt.day,
          aTod.hour,
          aTod.minute,
        );
        arrAt = candidate.isAfter(depAt)
            ? candidate
            : candidate.add(const Duration(days: 1));
      } else {
        arrAt = depAt.add(const Duration(hours: 2));
      }

      final stopsGeo =
          widget.draft.intermediateStopPlaces.whereType<GeoPlace>().toList();

      await ref.read(tripsRepositoryProvider).createTrip(
            fromSettlement: depPlace.displayLabel,
            toSettlement: dstPlace.displayLabel,
            fromPlaceId: depPlace.placeId,
            toPlaceId: dstPlace.placeId,
            fromCoords: depPlace.coords,
            toCoords: dstPlace.coords,
            stopsGeo: stopsGeo,
            segmentPrices: widget.draft.stopPrices,
            vehicleId: widget.draft.selectedVehicle?.id,
            intermediateStops: stopsGeo.map((s) => s.displayLabel).toList(),
            departureAt: depAt,
            arrivalAt: arrAt,
            priceRub: widget.draft.basePrice.round().clamp(0, 100000),
            boardingMinPriceRub:
                widget.draft.boardingMinPrice.round().clamp(0, 100000),
            seatsTotal: widget.draft.passengerSeats.clamp(1, 60),
            vehicleType: widget.draft.vehicleType == TripVehicleType.bus
                ? 'bus'
                : 'car',
            allowsLuggage: widget.draft.allowsLuggage,
            allowsPets: widget.draft.allowsPets,
            hasChildSeat: widget.draft.hasChildSeat,
            allowsParcel: widget.draft.allowsParcel,
            parcelSizes: widget.draft.selectedParcelSizes
                .map((e) => e.name.toUpperCase())
                .toList(),
            bookingMode: _bookingType == BookingApprovalType.instant
                ? 'instant'
                : 'standard',
          );

      ref.invalidate(myDriverTripsProvider);
      ref.invalidate(tripsSearchProvider);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => DriverTripPublishedScreen(
            draft: widget.draft,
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
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  void _onPublishTrip() {
    // If daily limit is reached (e.g. 2 published trips on this car today)
    if (widget.draft.publishedTripsToday >= 2) {
      _showLimitReachedDialog();
      return;
    }

    widget.draft.bookingType = _bookingType;
    _showPublishConfirmationBottomSheet();
  }

  Widget _buildLimitClockIllustration() {
    return SizedBox(
      width: 79,
      height: 70,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Clock circular frame
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF8E8E93),
                width: 2.5,
              ),
            ),
            child: const Center(
              child: Text(
                '24',
                style: TextStyle(
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: Color(0xFF4A4A4A),
                ),
              ),
            ),
          ),
          // Rotating arrow indicator
          const Positioned(
            top: 4,
            right: 18,
            child: Icon(
              Icons.refresh_rounded,
              size: 20,
              color: Color(0xFF8E8E93),
            ),
          ),
          // Red exclamation alert triangle badge
          Positioned(
            bottom: 2,
            right: 8,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_rounded,
                size: 26,
                color: Color(0xFFF04438),
              ),
            ),
          ),
          // Little sparkles around
          const Positioned(
            top: 2,
            left: 8,
            child: Icon(
              Icons.auto_awesome,
              size: 14,
              color: Color(0xFFB0B0B0),
            ),
          ),
          const Positioned(
            top: 14,
            right: 4,
            child: Icon(
              Icons.auto_awesome,
              size: 12,
              color: Color(0xFFB0B0B0),
            ),
          ),
        ],
      ),
    );
  }

  void _showLimitReachedDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 343),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
          decoration: ShapeDecoration(
            color: const Color(0xFFF1F2F3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Clock 24h illustration
              _buildLimitClockIllustration(),
              const SizedBox(height: 16),

              // Title: "Достигнут лимит на сегодня"
              const Text(
                'Достигнут лимит на сегодня',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 20,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.20,
                ),
              ),
              const SizedBox(height: 8),

              // Subtitle
              const Text(
                'На легковой автомобиль можно опубликовать не более 1 поездки в сутки в двух направлениях (туда и обратно). Сегодня у вас уже 2 публикации.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
              ),
              const SizedBox(height: 20),

              // Progress bars
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Туда 1/1
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Туда',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                      Text(
                        '1/ 1',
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
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 7,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Обратно 1/1
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Обратно',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                      Text(
                        '1/ 1',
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
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 7,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Buttons: Сохранить как шаблон & Отмена
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Button 1: Сохранить как шаблон
                  InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _onSaveTemplate();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: const Color(0xFF1EB74D),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Сохранить как шаблон',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.38,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Button 2: Отмена
                  InkWell(
                    onTap: () => Navigator.pop(ctx),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(
                            width: 1,
                            color: Color(0xFF1EB74D),
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Отмена',
                        textAlign: TextAlign.center,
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
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  void _showPublishConfirmationBottomSheet() {
    bool isStopsExpanded = true;

    final depPoint = widget.draft.departurePoint.isNotEmpty
        ? widget.draft.departurePoint
        : 'Победителей 1, Минск';
    final destPoint = widget.draft.destinationPoint.isNotEmpty
        ? widget.draft.destinationPoint
        : 'Рынок местный, Могилев';
    final stopsCount = widget.draft.intermediateStops.isNotEmpty
        ? widget.draft.intermediateStops.length
        : 1;

    // Date & Time formatting
    final d = widget.draft.departureDate ?? DateTime(2026, 6, 4);
    final t = widget.draft.departureTime ?? const TimeOfDay(hour: 8, minute: 0);
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}, ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    final basePrice = widget.draft.basePrice > 0 ? widget.draft.basePrice : 1200.0;

    // Extra services calculation
    int extraCount = 0;
    double extraPrice = 0;
    if (widget.draft.hasChildSeat) {
      extraCount++;
      extraPrice += widget.draft.childSeatPrice;
    }
    if (widget.draft.allowsLuggage) {
      extraCount++;
      extraPrice += widget.draft.luggagePrice;
    }
    if (widget.draft.allowsPets) {
      extraCount++;
      extraPrice += widget.draft.petsPrice;
    }
    if (widget.draft.allowsParcel) {
      extraCount++;
      extraPrice += widget.draft.parcelPrice;
    }
    if (extraCount == 0) {
      extraCount = 2;
      extraPrice = 300.0;
    }

    final carName = widget.draft.selectedVehicle != null
        ? '${widget.draft.selectedVehicle!.makeAndModel}, ${widget.draft.selectedVehicle!.licensePlate}'
        : 'Toyota Camry, 7841HX-7';

    final bookingTypeName = _bookingType == BookingApprovalType.standard
        ? 'Стандартное'
        : 'Быстрое бронирование';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.92,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Handle bar: 43x5, #CACBCE
                    Center(
                      child: Container(
                        width: 43,
                        height: 5,
                        margin: const EdgeInsets.only(top: 8, bottom: 12),
                        decoration: ShapeDecoration(
                          color: const Color(0xFFCACBCE),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),

                    // Scrollable summary list
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          // Title: "Опубликовать поездку?"
                          const Text(
                            'Опубликовать поездку?',
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 17,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w700,
                              height: 1.29,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Subtitle explanation
                          const Text(
                            'После публикации пассажиры смогут увидеть и забронировать места. Изменить поездку можно будет до того, как присоединится первый пассажир.',
                            style: TextStyle(
                              color: Color(0x7F0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w400,
                              height: 1.33,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // White Card with Summary Rows matching Figma pixel-perfect
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                // Row 1: Точка посадки
                                _buildSummaryRow(
                                  label: 'Точка посадки',
                                  value: depPoint,
                                  showChevron: true,
                                ),

                                // Row 2: Пункт назначения
                                _buildSummaryRow(
                                  label: 'Пункт назначения',
                                  value: destPoint,
                                  showChevron: true,
                                ),

                                // Row 3: Доп. остановки
                                _buildSummaryRow(
                                  label: 'Доп. остановки',
                                  value: '$stopsCount',
                                  showChevron: true,
                                ),

                                // Row 4: Дата и время
                                _buildSummaryRow(
                                  label: 'Дата и время',
                                  value: dateStr,
                                  showChevron: true,
                                ),

                                // Row 5: Стоимость поездки
                                _buildSummaryRow(
                                  label: 'Стоимость поездки',
                                  value: '${basePrice.toStringAsFixed(0)} ₽',
                                  isValueBold: true,
                                  showChevron: false,
                                ),

                                // Expandable Row: Между остановками
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          const Text(
                                            'Между остановками',
                                            style: TextStyle(
                                              color: Color(0x7F0C0C0C),
                                              fontSize: 15,
                                              fontFamily: 'Gilroy',
                                              fontWeight: FontWeight.w400,
                                              height: 1.33,
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              setModalState(() {
                                                isStopsExpanded =
                                                    !isStopsExpanded;
                                              });
                                            },
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Container(
                                              height: 24,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: ShapeDecoration(
                                                shape: RoundedRectangleBorder(
                                                  side: const BorderSide(
                                                    width: 1,
                                                    color: Color(0xFF1EB74D),
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Text(
                                                    'Смотреть стоимость',
                                                    style: TextStyle(
                                                      color: Color(0xFF1EB74D),
                                                      fontSize: 11,
                                                      fontFamily: 'Gilroy',
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      height: 1.18,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    isStopsExpanded
                                                        ? Icons.keyboard_arrow_up_rounded
                                                        : Icons.keyboard_arrow_down_rounded,
                                                    size: 14,
                                                    color:
                                                        const Color(0xFF1EB74D),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Expanded list of stop prices
                                      if (isStopsExpanded) ...[
                                        const SizedBox(height: 12),
                                        _buildStopPriceSubrow(
                                          fromTo:
                                              'Улица Солнечная, дом 1 - Улица Ленина, дом 5',
                                          price: '150₽',
                                        ),
                                        const SizedBox(height: 8),
                                        _buildStopPriceSubrow(
                                          fromTo:
                                              'Улица Ленина, дом 5 - Улица Пушкина, дом 10',
                                          price: '150₽',
                                        ),
                                        const SizedBox(height: 8),
                                        _buildStopPriceSubrow(
                                          fromTo:
                                              'Улица Пушкина, дом 10 - Улица Лунная, дом 2',
                                          price: '150₽',
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: Color(0xFFE4E5E6),
                                ),

                                // Row 6: Цена доп. услуг
                                _buildSummaryRow(
                                  label: 'Цена доп. услуг',
                                  value: '${extraPrice.toStringAsFixed(0)} ₽',
                                  showChevron: true,
                                ),

                                // Row 7: Автомобиль
                                _buildSummaryRow(
                                  label: 'Автомобиль',
                                  value: carName,
                                  showChevron: true,
                                ),

                                // Row 8: Доп услуги
                                _buildSummaryRow(
                                  label: 'Доп услуги',
                                  value: '$extraCount',
                                  showChevron: true,
                                ),

                                // Row 9: Тип бронирования
                                _buildSummaryRow(
                                  label: 'Тип бронирования',
                                  value: bookingTypeName,
                                  showChevron: true,
                                  isLast: true,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                    // Action buttons: Отмена & Да, опубликовать
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          // Button: Отмена
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.pop(ctx),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                alignment: Alignment.center,
                                decoration: ShapeDecoration(
                                  color: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                      width: 1,
                                      color: Color(0xFF1EB74D),
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Отмена',
                                  textAlign: TextAlign.center,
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
                          ),
                          const SizedBox(width: 9),

                          // Button: Да, опубликовать
                          Expanded(
                            child: InkWell(
                              onTap: _isPublishing
                                  ? null
                                  : () async {
                                      Navigator.pop(ctx);
                                      await _publishTripToServer();
                                    },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                alignment: Alignment.center,
                                decoration: ShapeDecoration(
                                  color: const Color(0xFF1EB74D),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Да, опубликовать',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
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
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    bool showChevron = false,
    bool isValueBold = false,
    bool isLast = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(
                  width: 1,
                  color: Color(0xFFE4E5E6),
                ),
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 175),
                child: Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: const Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight:
                        isValueBold ? FontWeight.w600 : FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ),
              if (showChevron) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Color(0xFF0C0C0C),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStopPriceSubrow({
    required String fromTo,
    required String price,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            fromTo,
            style: const TextStyle(
              color: Color(0x7F0C0C0C),
              fontSize: 13,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.38,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          price,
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

  void _onSaveTemplate() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Шаблон поездки сохранен в вашем профиле',
          style: TextStyle(fontFamily: 'Gilroy'),
        ),
        backgroundColor: const Color(0xFF1EB74D),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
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
          child: Column(
            children: [
              // Header matching Figma pixel-perfect
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 1,
                      color: Color(0xFFE4E5E6),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 48,
                      padding: const EdgeInsets.only(left: 8),
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: Color(0xFF0C0C0C),
                          ),
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Новый заказ',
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
                    const SizedBox(width: 56),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 20),
                  children: [
                    // Step indicator: "Шаг 6 из 6" (aligned right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 6 из 6',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                            height: 1.33,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Section Title: "Тип бронирования"
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Тип бронирования',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // White Card matching Figma pixel-perfect
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Card 1: Стандартное
                          _buildBookingTypeCard(
                            type: BookingApprovalType.standard,
                            title: 'Стандартное',
                            subtitle:
                                'Вы рассматриваете каждую заявку отдельно',
                            bullets: const [
                              'Вы получаете уведомление о заявке',
                              'Можете перейти в профиль пассажира',
                              'Подтверждаете или отклоняете бронь',
                              'После подтверждения пассажир оплачивает',
                            ],
                            isSelected:
                                _bookingType == BookingApprovalType.standard,
                            onTap: () => setState(() =>
                                _bookingType = BookingApprovalType.standard),
                          ),

                          const SizedBox(height: 11),

                          // Card 2: Быстрое бронирование
                          _buildBookingTypeCard(
                            type: BookingApprovalType.instant,
                            title: 'Быстрое бронирование',
                            subtitle: 'Без подтверждения каждой заявки',
                            bullets: const [
                              'Пассажир сразу оплачивает место',
                              'Подтверждение не требуется',
                              'Подходит для постоянных маршрутов',
                            ],
                            isSelected:
                                _bookingType == BookingApprovalType.instant,
                            onTap: () => setState(() =>
                                _bookingType = BookingApprovalType.instant),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // Bottom Actions matching Figma
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Button 1: "Опубликовать поездку"
                          InkWell(
                            onTap: _onPublishTrip,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF1EB74D),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Опубликовать поездку',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w600,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Button 2: "Сохранить шаблон"
                          InkWell(
                            onTap: _onSaveTemplate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                    width: 1,
                                    color: Color(0xFF1EB74D),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Сохранить шаблон',
                                textAlign: TextAlign.center,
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
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingTypeCard({
    required BookingApprovalType type,
    required String title,
    required String subtitle,
    required List<String> bullets,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: ShapeDecoration(
          color: isSelected ? const Color(0x1E1EB74D) : Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 1,
              color: isSelected
                  ? const Color(0xFF1EB74D)
                  : const Color(0xFFE4E5E6),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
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
                  const SizedBox(height: 2),

                  // Subtitle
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
                  const SizedBox(height: 8),

                  // Bullets
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: bullets.map((bullet) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const ShapeDecoration(
                                color: Color(0x7F0C0C0C),
                                shape: OvalBorder(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                bullet,
                                style: const TextStyle(
                                  color: Color(0x7F0C0C0C),
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Radio Button matching Figma: 20x20
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF1EB74D),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Container(
                      width: 13.33,
                      height: 13.33,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1EB74D),
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
