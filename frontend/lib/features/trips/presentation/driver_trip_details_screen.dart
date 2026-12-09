import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/models/booking_model.dart';
import 'package:blablacar_ru/core/models/trip_model.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/core/widgets/app_media.dart';
import 'package:blablacar_ru/core/widgets/mapbox_route_map.dart';
import 'package:blablacar_ru/features/profile/presentation/public_user_profile_screen.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_booking_request_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step2_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_edit_trip_step2_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_passenger_profile_screen.dart';

/// Screen: "Поездка" (Driver Trip Details)
/// Displays route with collapsible stops, pricing breakdown, Mapbox route map,
/// date/seats, extra services, live passenger requests with confirm/reject, and trip card.
class DriverTripDetailsScreen extends ConsumerStatefulWidget {
  final TripCreationDraft draft;
  final String? tripId;
  final TripItem? tripItem;
  final int bookedPassengersCount;
  final int totalSeats;
  final int cancellationsLast30Days;
  final bool isCompleted;

  const DriverTripDetailsScreen({
    super.key,
    required this.draft,
    this.tripId,
    this.tripItem,
    this.bookedPassengersCount = 0,
    this.totalSeats = 24,
    this.cancellationsLast30Days = 0,
    this.isCompleted = false,
  });

  @override
  ConsumerState<DriverTripDetailsScreen> createState() =>
      _DriverTripDetailsScreenState();
}

class _DriverTripDetailsScreenState
    extends ConsumerState<DriverTripDetailsScreen> {
  bool _stopsExpanded = true;
  bool _showMenu = false;
  bool _passengerIntakeClosed = false;
  int _savedAvailableSeatsBeforeClose = 0;
  bool _showSavedToast = false;
  String _toastMessage = 'Изменения сохранены';
  late int _totalSeats;
  late int _availableSeats;
  late int _cancellationsCount;
  bool _driverBlocked30Days = false;
  String? _decidingBookingId;

  @override
  void initState() {
    super.initState();
    _totalSeats = widget.totalSeats;
    _availableSeats =
        (_totalSeats - widget.bookedPassengersCount).clamp(0, _totalSeats);
    _cancellationsCount = widget.cancellationsLast30Days;
  }

  bool get _canEditTrip =>
      !widget.isCompleted && widget.bookedPassengersCount == 0;

  void _showTransferPassengersSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF1F2F3),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 43,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCACBCE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Передать пассажиров',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 18,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.bookedPassengersCount > 0
                    ? 'Выберите передачу ${widget.bookedPassengersCount} забронированных пассажиров свободному водителю на этом маршруте.'
                    : 'Заявка на передачу пассажиров будет отправлена доступным водителям на этом же маршруте.',
                style: const TextStyle(
                  color: Color(0xFF61636B),
                  fontSize: 14,
                  fontFamily: 'Gilroy',
                  height: 1.38,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1EB74D),
                          side: const BorderSide(color: Color(0xFF1EB74D)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Отмена',
                          style: TextStyle(
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Запрос на передачу пассажиров отправлен'),
                              backgroundColor: Color(0xFF1EB74D),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1EB74D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Передать',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }

  void _openEditTrip() async {
    setState(() => _showMenu = false);

    if (!_canEditTrip) {
      _showEditUnavailableBottomSheet();
      return;
    }

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DriverEditTripStep2Screen(draft: widget.draft),
      ),
    );

    if (saved == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _showEditUnavailableBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF1F2F3),
      barrierColor: const Color(0x660C0C0C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 43,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCACBCE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Редактирование недоступно',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 17,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                    height: 1.29,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'К поездке уже присоединились пассажиры. Маршрут, время и стоимость изменить нельзя',
                  style: TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () => Navigator.pop(ctx),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFF1EB74D),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Понятно',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1EB74D),
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.33,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditSeatsSheet() {
    if (widget.isCompleted) return;
    int tempSeats = _totalSeats;
    final minSeats = widget.bookedPassengersCount.clamp(1, 50);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF1F2F3),
      barrierColor: const Color(0x660C0C0C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final changed = tempSeats != _totalSeats;
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 43,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCACBCE),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Количество мест',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 17,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                          height: 1.29,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // White card matching Figma
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Количество мест:',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                            Row(
                              children: [
                                InkWell(
                                  onTap: tempSeats > minSeats
                                      ? () => setModalState(() => tempSeats--)
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: const Color(0xFFE4E5E6),
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.remove_circle_rounded,
                                      size: 24,
                                      color: tempSeats > minSeats
                                          ? const Color(0xFF0C0C0C)
                                          : const Color(0xFF83848A),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 72,
                                  child: Text(
                                    '$tempSeats',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 15,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w400,
                                      height: 1.33,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: tempSeats < 50
                                      ? () => setModalState(() => tempSeats++)
                                      : null,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: const Color(0xFFE4E5E6),
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.add_circle_rounded,
                                      size: 24,
                                      color: tempSeats < 50
                                          ? const Color(0xFF0C0C0C)
                                          : const Color(0xFFCACBCE),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Save button (grey outline when unchanged, green when changed)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: InkWell(
                        onTap: changed
                            ? () {
                                setState(() {
                                  _totalSeats = tempSeats;
                                  _availableSeats =
                                      (_totalSeats - widget.bookedPassengersCount)
                                          .clamp(0, _totalSeats);
                                  _toastMessage = 'Изменения сохранены';
                                  _showSavedToast = true;
                                });
                                Navigator.pop(ctx);
                              }
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: changed
                                ? const Color(0xFF1EB74D)
                                : Colors.transparent,
                            border: changed
                                ? null
                                : Border.all(
                                    color: const Color(0xFFE4E5E6),
                                    width: 1,
                                  ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Сохранить',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: changed
                                  ? Colors.white
                                  : const Color(0xFF95969C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                        ),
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

  void _onRepeatTripPressed() {
    final repeatedDraft = TripCreationDraft(
      vehicleType: widget.draft.vehicleType,
      departurePoint: widget.draft.departurePoint,
      destinationPoint: widget.draft.destinationPoint,
      intermediateStops: List<String>.from(widget.draft.intermediateStops),
      passengerSeats: widget.draft.passengerSeats,
      basePrice: widget.draft.basePrice,
      boardingMinPrice: widget.draft.boardingMinPrice,
      stopPrices: Map<String, double>.from(widget.draft.stopPrices),
      selectedCar: widget.draft.selectedCar,
      selectedVehicle: widget.draft.selectedVehicle,
      hasChildSeat: widget.draft.hasChildSeat,
      allowsPets: widget.draft.allowsPets,
      allowsLuggage: widget.draft.allowsLuggage,
      allowsParcel: widget.draft.allowsParcel,
      parcelSize: widget.draft.parcelSize,
      bookingType: widget.draft.bookingType,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriverCreateTripStep2Screen(draft: repeatedDraft),
      ),
    );
  }

  void _onCancelTripPressed() {
    final hasPassengers = widget.bookedPassengersCount > 0;
    final nextCancelCount = hasPassengers ? _cancellationsCount + 1 : 0;
    final willTriggerBan = hasPassengers && nextCancelCount >= 2;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            hasPassengers
                ? 'Нарушение правил сообщества'
                : 'Отменить поездку?',
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 18,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            willTriggerBan
                ? 'К поездке уже присоединились пассажиры. Это ваша 2-я отмена за 30 дней — аккаунт водителя будет автоматически заблокирован на 30 дней (информация передаётся администратору).'
                : hasPassengers
                    ? 'К поездке уже присоединился пассажир. При отмене вы получите предупреждение о нарушении правил сообщества. При 2 отменах за 30 дней аккаунт блокируется на 30 дней.'
                    : 'Вы уверены, что хотите отменить и удалить эту поездку? Пассажиры ещё не присоединились, штрафов не будет.',
            style: const TextStyle(
              color: Color(0xFF61636B),
              fontSize: 14,
              fontFamily: 'Gilroy',
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Назад',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEB4244),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                if (widget.tripId != null) {
                  try {
                    await ref
                        .read(tripsRepositoryProvider)
                        .cancelTrip(widget.tripId!);
                    ref.invalidate(myDriverTripsProvider);
                    ref.invalidate(tripsSearchProvider);
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Не удалось отменить поездку: $e'),
                        backgroundColor: const Color(0xFFEB4244),
                      ),
                    );
                    return;
                  }
                }
                if (!mounted) return;
                setState(() {
                  if (hasPassengers) {
                    _cancellationsCount = nextCancelCount;
                    if (_cancellationsCount >= 2) {
                      _driverBlocked30Days = true;
                    }
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _driverBlocked30Days
                          ? 'Поездка отменена. Водитель заблокирован на 30 дней (2 отмены за 30 дней).'
                          : hasPassengers
                              ? 'Поездка отменена. Вынесено предупреждение о нарушении правил сообщества.'
                              : 'Поездка отменена и перенесена в «Завершенные»',
                    ),
                    backgroundColor: const Color(0xFFEB4244),
                  ),
                );
                Navigator.of(context).pop('cancelled');
              },
              child: const Text(
                'Отменить поездку',
                style: TextStyle(
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stops = widget.tripId != null
        ? widget.draft.intermediateStops
        : (widget.draft.intermediateStops.isNotEmpty
            ? widget.draft.intermediateStops
            : const ['Улица Ленина, дом 5', 'Улица Пушкина, дом 10']);
    final startPoint = widget.draft.departurePoint.isNotEmpty
        ? widget.draft.departurePoint
        : 'Улица Солнечная, дом 1';
    final endPoint = widget.draft.destinationPoint.isNotEmpty
        ? widget.draft.destinationPoint
        : 'Улица Лунная, дом 2';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // Header
                  _buildHeader(),

                  // Scrollable body
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (_showMenu) setState(() => _showMenu = false);
                      },
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 120),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            // Section Title: "Маршрут"
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Маршрут',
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

                            // Card 1: Route & Pricing breakdown
                            _buildRouteAndPricingCard(
                              startPoint: startPoint,
                              stops: stops,
                              endPoint: endPoint,
                            ),
                            const SizedBox(height: 12),

                            // Mapbox Route Map
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: MapboxRouteMap(
                                fromCoords: widget.tripItem?.fromCoords,
                                toCoords: widget.tripItem?.toCoords,
                                fromLabel: startPoint,
                                toLabel: endPoint,
                                height: 185,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Card 2: Date, Seats, Arrival, Options
                            _buildDetailsCard(),

                            // Section: "Заявки пассажиров" (live) or mock "Пассажиры"
                            if (widget.tripId != null) ...[
                              const SizedBox(height: 20),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'Заявки пассажиров',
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
                              _buildLiveBookingsSection(
                                startPoint: startPoint,
                                stops: stops,
                                endPoint: endPoint,
                              ),
                            ] else if (widget.bookedPassengersCount > 0) ...[
                              const SizedBox(height: 20),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'Пассажиры',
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
                              _buildPassengersCard(),
                            ],

                            const SizedBox(height: 20),

                            // Section Title: "Водитель"
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Водитель',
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

                            // Card 3: Driver & Vehicle Card
                            _buildDriverCard(),
                            const SizedBox(height: 12),

                            // Card 4: Full Trip Price Summary
                            _buildFullPriceCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Dropdown Menu: 3 actions matching Figma
              if (_showMenu)
                Positioned(
                  right: 16,
                  top: 56,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: 295,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF1F2F3),
                          width: 1,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x330C0C0D),
                            blurRadius: 40,
                            offset: Offset(0, 16),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Изменить количество мест
                          InkWell(
                            onTap: () {
                              setState(() => _showMenu = false);
                              _showEditSeatsSheet();
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE4E5E6),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.event_seat_rounded,
                                    size: 18,
                                    color: Color(0xFF0C0C0C),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Изменить количество мест',
                                      style: TextStyle(
                                        color: Color(0xFF0C0C0C),
                                        fontSize: 17,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w400,
                                        height: 1.29,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 2. Редактировать
                          InkWell(
                            onTap: _openEditTrip,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE4E5E6),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_rounded,
                                    size: 18,
                                    color: _canEditTrip
                                        ? const Color(0xFF0C0C0C)
                                        : const Color(0xFF95969C),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Редактировать',
                                      style: TextStyle(
                                        color: _canEditTrip
                                            ? const Color(0xFF0C0C0C)
                                            : const Color(0xFF95969C),
                                        fontSize: 17,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w400,
                                        height: 1.29,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 3. Передать пассажиров
                          InkWell(
                            onTap: () {
                              setState(() => _showMenu = false);
                              _showTransferPassengersSheet();
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFE4E5E6),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.groups_rounded,
                                    size: 18,
                                    color: Color(0xFF0C0C0C),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Передать пассажиров',
                                      style: TextStyle(
                                        color: Color(0xFF0C0C0C),
                                        fontSize: 17,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w400,
                                        height: 1.29,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 4. Завершить / Возобновить приём пассажиров
                          InkWell(
                            onTap: () {
                              final closing = !_passengerIntakeClosed;
                              setState(() {
                                _showMenu = false;
                                if (closing) {
                                  _savedAvailableSeatsBeforeClose =
                                      _availableSeats > 0
                                          ? _availableSeats
                                          : (_totalSeats -
                                                  widget.bookedPassengersCount)
                                              .clamp(1, _totalSeats);
                                  _passengerIntakeClosed = true;
                                  _availableSeats = 0;
                                } else {
                                  _passengerIntakeClosed = false;
                                  _availableSeats =
                                      _savedAvailableSeatsBeforeClose > 0
                                          ? _savedAvailableSeatsBeforeClose
                                          : (_totalSeats -
                                                  widget.bookedPassengersCount)
                                              .clamp(1, _totalSeats);
                                }
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    closing
                                        ? 'Приём пассажиров завершён'
                                        : 'Приём пассажиров возобновлён',
                                  ),
                                  backgroundColor: const Color(0xFF1EB74D),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Icon(
                                    _passengerIntakeClosed
                                        ? Icons.person_add_alt_1_rounded
                                        : Icons.person_remove_rounded,
                                    size: 18,
                                    color: _passengerIntakeClosed
                                        ? const Color(0xFF1EB74D)
                                        : const Color(0xFF0C0C0C),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _passengerIntakeClosed
                                          ? 'Возобновить приём пассажиров'
                                          : 'Завершить приём пассажиров',
                                      style: TextStyle(
                                        color: _passengerIntakeClosed
                                            ? const Color(0xFF1EB74D)
                                            : const Color(0xFF0C0C0C),
                                        fontSize: 17,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w400,
                                        height: 1.29,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Sticky Bottom Action Button:
              // Completed trip -> green "Повторить поездку"
              // Active trip -> red "Отменить поездку"
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  color: const Color(0xFFF1F2F3),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: InkWell(
                    onTap: widget.isCompleted
                        ? _onRepeatTripPressed
                        : _onCancelTripPressed,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: widget.isCompleted
                            ? const Color(0xFF1EB74D)
                            : const Color(0xFFEB4244),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.isCompleted
                            ? 'Повторить поездку'
                            : 'Отменить поездку',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Floating Saved Toast ("Изменения сохранены") matching Figma
              if (_showSavedToast)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Container(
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
                        Expanded(
                          child: Text(
                            _toastMessage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w400,
                              height: 1.38,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              setState(() => _showSavedToast = false),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // MARK: - Header
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: const Color(0xFFF1F2F3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button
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
                size: 24,
              ),
            ),
          ),

          // Title
          const Text(
            'Поездка',
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 20,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w700,
              height: 1.20,
            ),
          ),

          // Overflow Menu Button ("...")
          GestureDetector(
            onTap: () => setState(() => _showMenu = !_showMenu),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Color(0xFFF7F7F8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.more_horiz_rounded,
                color: Color(0xFF0C0C0C),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Card 1: Route & Pricing Breakdown
  Widget _buildRouteAndPricingCard({
    required String startPoint,
    required List<String> stops,
    required String endPoint,
  }) {
    final price = widget.draft.basePrice > 0 ? widget.draft.basePrice : 600.0;
    const commission = 50.0;
    final driverNet = (price - commission).clamp(0, double.infinity);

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
          // Start point
          _buildPointRow(
            indicator: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF0C0C0C),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            label: startPoint,
            fontSize: 15,
          ),

          // Collapsible stops pill
          if (stops.isNotEmpty) ...[
            _buildDashedConnector(),
            Row(
              children: [
                SizedBox(
                  width: 10,
                  child: Center(
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0x7F0C0C0C),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _stopsExpanded = !_stopsExpanded),
                  child: Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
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
                        Text(
                          '${stops.length} ${_pluralStops(stops.length)}',
                          style: const TextStyle(
                            color: Color(0xFF1EB74D),
                            fontSize: 11,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _stopsExpanded
                              ? Icons.keyboard_arrow_down_rounded
                              : Icons.keyboard_arrow_right_rounded,
                          size: 14,
                          color: const Color(0xFF1EB74D),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Expanded intermediate stops
            if (_stopsExpanded)
              for (final stop in stops) ...[
                _buildDashedConnector(),
                _buildPointRow(
                  indicator: SizedBox(
                    width: 10,
                    child: Center(
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0x7F0C0C0C),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  label: stop,
                  fontSize: 13,
                ),
              ],
          ],

          _buildDashedConnector(),

          // End point
          _buildPointRow(
            indicator: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0C0C0C), width: 2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            label: endPoint,
            fontSize: 15,
          ),

          const SizedBox(height: 12),

          // Row: Стоимость + Комиссия
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  title: 'Стоимость',
                  value: '${price.toStringAsFixed(0)} ₽',
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _buildStatBox(
                  title: 'Комиссия',
                  value: '${commission.toStringAsFixed(0)} ₽',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row: К оплате водителю
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'К оплате водителю',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
                Text(
                  '${driverNet.toStringAsFixed(0)} ₽',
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
          ),
        ],
      ),
    );
  }

  // MARK: - Card 2: Date, Seats, Options
  Widget _buildDetailsCard() {
    final trip = widget.tripItem;
    final depDate = widget.draft.departureDate ?? DateTime.now();
    final depTime =
        widget.draft.departureTime ?? const TimeOfDay(hour: 8, minute: 0);
    final arrTime =
        widget.draft.arrivalTime ?? const TimeOfDay(hour: 18, minute: 0);
    final dateText = trip != null
        ? '${trip.dateLabel}, ${trip.departureTimeLabel}'
        : '${depDate.day} ${_monthRu(depDate.month)}, '
            '${depTime.hour.toString().padLeft(2, '0')}:${depTime.minute.toString().padLeft(2, '0')}';
    final arrivalText = trip != null
        ? 'Прибытие ~${trip.arrivalTimeLabel}'
        : 'Прибытие ~${arrTime.hour.toString().padLeft(2, '0')}:${arrTime.minute.toString().padLeft(2, '0')}';
    final allowsLuggage = trip?.allowsLuggage ?? widget.draft.allowsLuggage;
    final allowsPets = trip?.allowsPets ?? widget.draft.allowsPets;
    final hasChildSeat = trip?.hasChildSeat ?? widget.draft.hasChildSeat;
    final allowsParcel = trip?.allowsParcel ?? widget.draft.allowsParcel;
    final parcelSizesText = (trip != null && trip.parcelSizes.isNotEmpty)
        ? trip.parcelSizes.join(', ')
        : 'S, M';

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
                  title: 'Дата и время',
                  value: dateText,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: GestureDetector(
                  onTap: _showEditSeatsSheet,
                  child: _buildStatBox(
                    title: 'Мест для пассажиров',
                    value: '$_availableSeats из $_totalSeats',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Arrival time
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 15, color: Color(0xFF61636B)),
              const SizedBox(width: 6),
              Text(
                arrivalText,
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
          if (allowsLuggage || allowsPets || hasChildSeat) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                if (allowsLuggage)
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.work_outline_rounded,
                          size: 15, color: Color(0xFF61636B)),
                      SizedBox(width: 4),
                      Text(
                        'С багажом',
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
                if (allowsPets)
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pets_rounded,
                          size: 15, color: Color(0xFF61636B)),
                      SizedBox(width: 4),
                      Text(
                        'С животными',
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
                if (hasChildSeat)
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.child_care_rounded,
                          size: 15, color: Color(0xFF61636B)),
                      SizedBox(width: 4),
                      Text(
                        'Дет. кресло',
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
            ),
          ],
          if (allowsParcel) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.inventory_2_outlined,
                    size: 15, color: Color(0xFF61636B)),
                const SizedBox(width: 4),
                const Text(
                  'С посылкой',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
                _buildSmallDot(),
                Text(
                  parcelSizesText,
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
          ],
        ],
      ),
    );
  }

  String _monthRu(int month) {
    const months = [
      'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  Future<void> _decideLiveBooking(
    DriverTripBookingItem booking,
    bool confirm,
  ) async {
    if (_decidingBookingId != null) return;
    setState(() => _decidingBookingId = booking.id);
    try {
      final repo = ref.read(bookingsRepositoryProvider);
      if (confirm) {
        await repo.confirmBooking(booking.id);
        if (!booking.isParcelOnly) {
          _availableSeats =
              (_availableSeats - booking.seatsCount).clamp(0, _totalSeats);
        }
      } else {
        await repo.rejectBooking(booking.id);
      }

      if (widget.tripId != null) {
        ref.invalidate(driverTripBookingsProvider(widget.tripId!));
      }
      ref.invalidate(myDriverTripsProvider);
      ref.invalidate(tripsSearchProvider);

      if (!mounted) return;
      setState(() {
        _toastMessage = confirm ? 'Бронь подтверждена' : 'Бронь отклонена';
        _showSavedToast = true;
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showSavedToast = false);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFEB4244),
        ),
      );
    } finally {
      if (mounted) setState(() => _decidingBookingId = null);
    }
  }

  Widget _buildLiveBookingsSection({
    required String startPoint,
    required List<String> stops,
    required String endPoint,
  }) {
    final tripId = widget.tripId!;
    final asyncBookings = ref.watch(driverTripBookingsProvider(tripId));

    return asyncBookings.when(
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF1EB74D)),
        ),
      ),
      error: (err, _) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              err.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF61636B), fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.invalidate(driverTripBookingsProvider(tripId)),
              child: const Text('Обновить'),
            ),
          ],
        ),
      ),
      data: (bookings) {
        if (bookings.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Пока нет входящих заявок от пассажиров',
              style: TextStyle(
                color: Color(0xFF61636B),
                fontSize: 14,
                fontFamily: 'Gilroy',
              ),
            ),
          );
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              for (int i = 0; i < bookings.length; i++) ...[
                if (i > 0) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFF1F2F3)),
                  const SizedBox(height: 12),
                ],
                _buildLiveBookingRow(
                  bookings[i],
                  startPoint: startPoint,
                  stops: stops,
                  endPoint: endPoint,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildLiveBookingRow(
    DriverTripBookingItem b, {
    required String startPoint,
    required List<String> stops,
    required String endPoint,
  }) {
    final isDeciding = _decidingBookingId == b.id;
    final statusColor = b.isConfirmed
        ? const Color(0xFF1EB74D)
        : (b.isRejected || b.status == 'cancelled')
            ? const Color(0xFFEB4244)
            : const Color(0xFFDBB109);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () async {
            if (!b.isPending) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DriverPassengerProfileScreen(
                    name: b.passengerName,
                    phoneNumber: b.passengerPhone,
                    rating: b.passengerRatingDisplay,
                    tripsCount: 0,
                    showContactInfo: b.isConfirmed,
                    showChatButton: b.isConfirmed,
                    pickupPoint: startPoint,
                    dropoffPoint: endPoint,
                  ),
                ),
              );
              return;
            }
            final decision = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => DriverBookingRequestScreen(
                  tripStartPoint: startPoint,
                  tripStops: stops,
                  tripEndPoint: endPoint,
                  passengerPickup: startPoint,
                  passengerDropoff: endPoint,
                  passengerName: b.passengerName,
                  passengerRating: b.passengerRatingDisplay,
                  passengerTripsCount: 0,
                  passengerPhone: b.passengerPhone,
                  requestedSeats: b.seatsCount,
                  availableSeats: _availableSeats,
                  totalSeats: _totalSeats,
                  pricePerSeat:
                      widget.draft.basePrice > 0 ? widget.draft.basePrice : 350,
                ),
              ),
            );
            if (decision != null && mounted) {
              await _decideLiveBooking(b, decision);
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              AppUserAvatar(
                name: b.passengerName,
                size: 38,
                avatarUrl: b.passengerAvatarUrl,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            b.passengerName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          b.statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Color(0xFFFFB800),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${b.passengerRatingDisplay} • ${b.isParcelOnly ? 'Посылка ${b.parcelSize ?? 'S'}' : '${b.seatsCount} мест.'} • ${b.isPaid ? 'Оплачено' : 'Не оплачено'}',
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
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Color(0xFF0C0C0C),
              ),
            ],
          ),
        ),
        if (b.isPending) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: OutlinedButton(
                    onPressed:
                        isDeciding ? null : () => _decideLiveBooking(b, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEB4244),
                      side: const BorderSide(color: Color(0xFFEB4244)),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Отклонить',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                    onPressed:
                        isDeciding ? null : () => _decideLiveBooking(b, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: isDeciding
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Подтвердить',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // MARK: - Passengers Card ("Пассажиры")
  Widget _buildPassengersCard() {
    final mockPassengers = [
      const _TripPassengerItem(
        name: 'Виктор О.',
        rating: '5 звезд, нет отзывов',
        tripsCount: 120,
        isConfirmed: false,
        statusLabel: 'Подтвердите бронь',
        statusColor: Color(0xFFEB4244),
      ),
      const _TripPassengerItem(
        name: 'Анна К.',
        rating: '4.9',
        tripsCount: 34,
        isConfirmed: false,
        statusLabel: 'Не подтвержден',
        statusColor: Color(0xFFDBB109),
      ),
      const _TripPassengerItem(
        name: 'Дмитрий С.',
        rating: '5.0',
        tripsCount: 9,
        isConfirmed: true,
        statusLabel: 'Ожидает оплаты',
        statusColor: Color(0xFF1EB74D),
      ),
    ];

    final visibleList =
        mockPassengers.take(widget.bookedPassengersCount.clamp(1, 3)).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (int i = 0; i < visibleList.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            InkWell(
              onTap: () => _showPassengerProfileSheet(visibleList[i]),
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE4E5E6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 22,
                      color: Color(0xFF61636B),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                visibleList[i].name,
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w600,
                                  height: 1.33,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (visibleList[i].statusLabel != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                visibleList[i].statusLabel!,
                                style: TextStyle(
                                  color: visibleList[i].statusColor ??
                                      const Color(0xFFDBB109),
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w400,
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ],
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
                            Text(
                              visibleList[i].rating,
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: Color(0xFF0C0C0C),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showPassengerProfileSheet(_TripPassengerItem passenger) async {
    if (!passenger.isConfirmed) {
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => DriverBookingRequestScreen(
            passengerName: passenger.name,
            passengerRating: passenger.rating,
            passengerTripsCount: passenger.tripsCount,
            availableSeats: _availableSeats,
            totalSeats: _totalSeats,
            pricePerSeat:
                widget.draft.basePrice > 0 ? widget.draft.basePrice : 600,
          ),
        ),
      );
      if (!mounted || result == null) return;
      setState(() {
        _toastMessage = result ? 'Бронь подтверждена' : 'Бронь отклонена';
        _showSavedToast = true;
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _showSavedToast = false);
        }
      });
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriverPassengerProfileScreen(
          name: passenger.name,
          rating: passenger.rating.replaceAll('.', ','),
          tripsCount: passenger.tripsCount,
          showContactInfo: passenger.isConfirmed,
          showChatButton: passenger.isConfirmed,
          pickupPoint: passenger.isConfirmed
              ? (widget.draft.departurePoint.isNotEmpty
                  ? widget.draft.departurePoint
                  : 'Улица Солнечная, дом 1')
              : null,
          dropoffPoint: passenger.isConfirmed
              ? (widget.draft.destinationPoint.isNotEmpty
                  ? widget.draft.destinationPoint
                  : 'Улица Лунная, дом 2')
              : null,
        ),
      ),
    );
  }

  // MARK: - Card 3: Driver & Vehicle Card
  Widget _buildDriverCard() {
    final driver = widget.tripItem?.driver;
    final selectedVehicle = widget.draft.selectedVehicle;
    final driverName = driver?.fullName ?? 'Водитель';
    final isBus = (widget.tripItem?.isBus ?? false) ||
        widget.draft.vehicleType == TripVehicleType.bus;
    final rawCar = driver?.carModel ?? selectedVehicle?.makeAndModel;
    final rawCarLower = (rawCar ?? '').toLowerCase();
    final isBusName = rawCarLower.contains('solaris') ||
        rawCarLower.contains('gazelle') ||
        rawCarLower.contains('sprinter') ||
        rawCarLower.contains('автобус') ||
        rawCarLower.contains('паз');
    final displayModel = isBus
        ? (isBusName ? rawCar! : 'Автобус')
        : (rawCar != null && rawCar.trim().isNotEmpty
            ? rawCar
            : 'Автомобиль');
    final rawPlate = driver?.carPlate ?? selectedVehicle?.licensePlate;
    final displayPlate = (rawPlate != null && rawPlate.trim().isNotEmpty)
        ? rawPlate
        : '—';
    final displayColor = (driver?.carColor ?? selectedVehicle?.color ?? '').trim();
    final vehiclePhotoUrl = driver?.carPhotoUrl ?? selectedVehicle?.photoUrl;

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
          // Driver profile row
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PublicUserProfileScreen(
                    userId: driver?.id,
                    fallbackName: driverName,
                    fallbackRating: driver?.ratingAvg ?? 5.0,
                    fallbackReviewsCount: driver?.reviewsCount ?? 0,
                    fallbackAvatarUrl: driver?.avatarUrl,
                    fallbackCarModel: displayModel,
                    fallbackCarPlate: displayPlate,
                    fallbackCarColor: displayColor,
                    fallbackCarPhotoUrl: vehiclePhotoUrl,
                    isDriver: true,
                    isBus: isBus,
                  ),
                ),
              );
            },
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                AppUserAvatar(
                  name: driverName,
                  size: 40,
                  avatarUrl: driver?.avatarUrl,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driverName,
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
                              driver == null || driver.reviewsCount == 0
                                  ? (driver?.ratingDisplay ??
                                      '5 звезд, нет отзывов')
                                  : driver.ratingAvg.toStringAsFixed(1),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 14,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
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
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: Color(0xFF0C0C0C),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Vehicle photo
          AppVehiclePhoto(
            height: 165,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            memoryBytes: selectedVehicle?.photoBytes,
            photoUrl: vehiclePhotoUrl,
            modelName: displayModel,
            colorLabel: displayColor,
            isBus: isBus,
          ),
          const SizedBox(height: 12),

          // Vehicle model & License plate
          Row(
            children: [
              Icon(
                isBus
                    ? Icons.directions_bus_outlined
                    : Icons.directions_car_outlined,
                size: 16,
                color: const Color(0xFF0C0C0C),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  displayColor.isNotEmpty
                      ? '$displayModel · $displayColor'
                      : displayModel,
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
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF0C0C0C),
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  displayPlate,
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
          ),
        ],
      ),
    );
  }

  // MARK: - Card 4: Price Summary
  Widget _buildFullPriceCard() {
    final price = widget.tripItem?.priceRub ??
        (widget.draft.basePrice > 0 ? widget.draft.basePrice.round() : 600);
    final minBoarding = widget.tripItem?.boardingMinPriceRub ??
        (widget.draft.boardingMinPrice > 0
            ? widget.draft.boardingMinPrice.round()
            : 0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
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
                ),
              ),
              Text(
                '$price ₽',
                style: const TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (minBoarding > 0) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Минимальная стоимость посадки',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  '$minBoarding ₽',
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // MARK: - Helpers
  Widget _buildPointRow({
    required Widget indicator,
    required String label,
    required double fontSize,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        indicator,
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF0C0C0C),
              fontSize: fontSize,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDashedConnector() {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 2, bottom: 2),
      child: Column(
        children: [
          Container(width: 2, height: 3, color: const Color(0x7F0C0C0C)),
          const SizedBox(height: 2),
          Container(width: 2, height: 3, color: const Color(0x7F0C0C0C)),
          const SizedBox(height: 2),
          Container(width: 2, height: 3, color: const Color(0x7F0C0C0C)),
        ],
      ),
    );
  }

  Widget _buildStatBox({required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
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

  Widget _buildSmallDot() {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        color: Color(0x7F0C0C0C),
        shape: BoxShape.circle,
      ),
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
}

class _TripPassengerItem {
  final String name;
  final String rating;
  final int tripsCount;
  final bool isConfirmed;
  final String? statusLabel;
  final Color? statusColor;

  const _TripPassengerItem({
    required this.name,
    required this.rating,
    required this.tripsCount,
    this.isConfirmed = true,
    this.statusLabel,
    this.statusColor,
  });
}
