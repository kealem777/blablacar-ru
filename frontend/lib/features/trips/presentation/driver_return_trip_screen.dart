import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:blablacar_ru/core/models/geo_place.dart';
import 'package:blablacar_ru/core/providers/app_providers.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_trip_published_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/widgets/passenger_address_picker_sheet.dart';

class DriverReturnTripScreen extends ConsumerStatefulWidget {
  final TripCreationDraft draft;

  const DriverReturnTripScreen({
    super.key,
    required this.draft,
  });

  @override
  ConsumerState<DriverReturnTripScreen> createState() =>
      _DriverReturnTripScreenState();
}

class _DriverReturnTripScreenState
    extends ConsumerState<DriverReturnTripScreen> {
  GeoPlace? _departurePlace;
  GeoPlace? _destinationPlace;
  late List<GeoPlace?> _intermediateStopPlaces;

  DateTime? _returnDate;
  TimeOfDay? _returnDepartureTime;
  TimeOfDay? _returnArrivalTime;
  bool _isPublishing = false;

  @override
  void initState() {
    super.initState();
    _departurePlace = widget.draft.destinationPlace;
    _destinationPlace = widget.draft.departurePlace;
    _intermediateStopPlaces =
        widget.draft.intermediateStopPlaces.reversed.toList();

    _returnDate = null;
    _returnDepartureTime = null;
    _returnArrivalTime = null;
  }

  List<String> get _intermediateStops => _intermediateStopPlaces
      .whereType<GeoPlace>()
      .map((e) => e.displayLabel)
      .toList();

  DateTime get _minReturnDateTime {
    final nowPlus = DateTime.now().add(const Duration(minutes: 5));
    final depDate = widget.draft.departureDate;
    final depTime = widget.draft.departureTime;
    if (depDate == null || depTime == null) return nowPlus;

    final outDep = DateTime(
      depDate.year,
      depDate.month,
      depDate.day,
      depTime.hour,
      depTime.minute,
    );
    DateTime outArr;
    final arrTime = widget.draft.arrivalTime;
    if (arrTime != null) {
      final candidate = DateTime(
        depDate.year,
        depDate.month,
        depDate.day,
        arrTime.hour,
        arrTime.minute,
      );
      outArr = candidate.isAfter(outDep)
          ? candidate
          : candidate.add(const Duration(days: 1));
    } else {
      outArr = outDep.add(const Duration(hours: 1));
    }
    return outArr.isAfter(nowPlus) ? outArr : nowPlus;
  }

  DateTime? get _selectedReturnDateTime {
    if (_returnDate == null || _returnDepartureTime == null) return null;
    return DateTime(
      _returnDate!.year,
      _returnDate!.month,
      _returnDate!.day,
      _returnDepartureTime!.hour,
      _returnDepartureTime!.minute,
    );
  }

  bool get _isReturnTooEarly {
    final sel = _selectedReturnDateTime;
    if (sel == null) return false;
    return sel.isBefore(_minReturnDateTime);
  }

  bool get _isPublishEnabled =>
      !_isPublishing &&
      _departurePlace != null &&
      _destinationPlace != null &&
      _intermediateStopPlaces.every((e) => e != null) &&
      _returnDate != null &&
      _returnDepartureTime != null &&
      _returnArrivalTime != null &&
      !_isReturnTooEarly;

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d.$m.$y';
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString();
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickRoutePlace({
    required String hintText,
    GeoPlace? initial,
    required void Function(GeoPlace) onPicked,
  }) async {
    final picked = await showPlacePickerSheet(
      context,
      initialQuery: initial?.title ?? '',
      hintText: hintText,
    );
    if (picked != null && mounted) {
      setState(() => onPicked(picked));
    }
  }

  // BottomSheet: Выбрать дату (только >= даты прибытия основного рейса)
  void _showDatePickerBottomSheet() {
    final minDt = _minReturnDateTime;
    final minDay = DateTime(minDt.year, minDt.month, minDt.day);
    final maxDay = minDay.add(const Duration(days: 60));

    DateTime tempSelected = _returnDate ?? minDay;
    if (tempSelected.isBefore(minDay)) tempSelected = minDay;
    DateTime viewingMonth = DateTime(tempSelected.year, tempSelected.month, 1);
    final minMonth = DateTime(minDay.year, minDay.month, 1);
    final maxMonth = DateTime(maxDay.year, maxDay.month, 1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            const monthNames = [
              'Январь',
              'Февраль',
              'Март',
              'Апрель',
              'Май',
              'Июнь',
              'Июль',
              'Август',
              'Сентябрь',
              'Октябрь',
              'Ноябрь',
              'Декабрь'
            ];
            const weekDays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];

            final firstDayOfMonth = viewingMonth;
            final daysInMonth =
                DateTime(viewingMonth.year, viewingMonth.month + 1, 0).day;
            final startOffset = firstDayOfMonth.weekday - 1;

            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                8 + MediaQuery.of(ctx).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 43,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7F7F7F),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Дата выезда',
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 18,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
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
                            Text(
                              '${monthNames[viewingMonth.month - 1]} ${viewingMonth.year}',
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 16,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_left,
                                    color: viewingMonth.isAfter(minMonth)
                                        ? const Color(0xFF0C0C0C)
                                        : const Color(0xFFCACBCE),
                                  ),
                                  onPressed: viewingMonth.isAfter(minMonth)
                                      ? () {
                                          setModalState(() {
                                            viewingMonth = DateTime(
                                              viewingMonth.year,
                                              viewingMonth.month - 1,
                                              1,
                                            );
                                          });
                                        }
                                      : null,
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.chevron_right,
                                    color: viewingMonth.isBefore(maxMonth)
                                        ? const Color(0xFF0C0C0C)
                                        : const Color(0xFFCACBCE),
                                  ),
                                  onPressed: viewingMonth.isBefore(maxMonth)
                                      ? () {
                                          setModalState(() {
                                            viewingMonth = DateTime(
                                              viewingMonth.year,
                                              viewingMonth.month + 1,
                                              1,
                                            );
                                          });
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: weekDays
                              .map((w) => Text(
                                    w,
                                    style: const TextStyle(
                                      color: Color(0x7F0C0C0C),
                                      fontSize: 12,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 8),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: 42,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            childAspectRatio: 1.1,
                          ),
                          itemBuilder: (context, index) {
                            final dayNumber = index - startOffset + 1;
                            if (dayNumber < 1 || dayNumber > daysInMonth) {
                              return const SizedBox.shrink();
                            }
                            final date = DateTime(
                              viewingMonth.year,
                              viewingMonth.month,
                              dayNumber,
                            );
                            final isAllowed =
                                !date.isBefore(minDay) && !date.isAfter(maxDay);
                            final isSelected =
                                tempSelected.year == date.year &&
                                    tempSelected.month == date.month &&
                                    tempSelected.day == date.day;

                            return InkWell(
                              onTap: isAllowed
                                  ? () {
                                      setModalState(() {
                                        tempSelected = date;
                                      });
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF1EB74D)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$dayNumber',
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : isAllowed
                                            ? const Color(0xFF0C0C0C)
                                            : const Color(0xFFCACBCE),
                                    fontSize: 14,
                                    fontFamily: 'Gilroy',
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _returnDate = tempSelected;
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: const Text(
                      'Выбрать',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // BottomSheet: Выбрать время
  void _showTimePickerBottomSheet({required bool isArrival}) {
    final current = isArrival ? _returnArrivalTime : _returnDepartureTime;
    int tempHour = current?.hour ?? 8;
    int tempMinute = (current != null && current.minute >= 30) ? 30 : 0;

    final hourList = List.generate(24, (i) => i);
    final minuteList = [0, 30];

    final hourInitIndex = hourList.indexOf(tempHour);
    final minuteInitIndex = minuteList.indexOf(tempMinute);

    final hourController = FixedExtentScrollController(
        initialItem: hourInitIndex >= 0 ? hourInitIndex : 8);
    final minuteController = FixedExtentScrollController(
        initialItem: minuteInitIndex >= 0 ? minuteInitIndex : 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                8 + MediaQuery.of(ctx).padding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 43,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7F7F7F),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isArrival ? 'Время прибытия' : 'Время выезда',
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 18,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Hours wheel
                        SizedBox(
                          width: 80,
                          child: ListWheelScrollView.useDelegate(
                            controller: hourController,
                            itemExtent: 40,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                tempHour = hourList[index];
                              });
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              builder: (context, index) {
                                if (index < 0 || index >= hourList.length) {
                                  return null;
                                }
                                final h = hourList[index];
                                final isSel = h == tempHour;
                                return Center(
                                  child: Text(
                                    h.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      color: isSel
                                          ? const Color(0xFF1EB74D)
                                          : const Color(0x7F0C0C0C),
                                      fontSize: isSel ? 22 : 18,
                                      fontFamily: 'Gilroy',
                                      fontWeight: isSel
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                );
                              },
                              childCount: hourList.length,
                            ),
                          ),
                        ),
                        const Text(
                          ':',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0C0C0C),
                          ),
                        ),
                        // Minutes wheel
                        SizedBox(
                          width: 80,
                          child: ListWheelScrollView.useDelegate(
                            controller: minuteController,
                            itemExtent: 40,
                            physics: const FixedExtentScrollPhysics(),
                            onSelectedItemChanged: (index) {
                              setModalState(() {
                                tempMinute = minuteList[index];
                              });
                            },
                            childDelegate: ListWheelChildBuilderDelegate(
                              builder: (context, index) {
                                if (index < 0 || index >= minuteList.length) {
                                  return null;
                                }
                                final m = minuteList[index];
                                final isSel = m == tempMinute;
                                return Center(
                                  child: Text(
                                    m.toString().padLeft(2, '0'),
                                    style: TextStyle(
                                      color: isSel
                                          ? const Color(0xFF1EB74D)
                                          : const Color(0x7F0C0C0C),
                                      fontSize: isSel ? 22 : 18,
                                      fontFamily: 'Gilroy',
                                      fontWeight: isSel
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                );
                              },
                              childCount: minuteList.length,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        if (isArrival) {
                          _returnArrivalTime =
                              TimeOfDay(hour: tempHour, minute: tempMinute);
                        } else {
                          _returnDepartureTime =
                              TimeOfDay(hour: tempHour, minute: tempMinute);
                        }
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: const Text(
                      'Выбрать',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _onPublishReturnTrip() async {
    if (!_isPublishEnabled) return;
    final depAt = _selectedReturnDateTime!;
    final aTod = _returnArrivalTime!;
    final candidateArr = DateTime(
      depAt.year,
      depAt.month,
      depAt.day,
      aTod.hour,
      aTod.minute,
    );
    final arrAt = candidateArr.isAfter(depAt)
        ? candidateArr
        : candidateArr.add(const Duration(days: 1));

    setState(() => _isPublishing = true);
    try {
      final stopsGeo = _intermediateStopPlaces.whereType<GeoPlace>().toList();
      await ref.read(tripsRepositoryProvider).createTrip(
            fromSettlement: _departurePlace!.displayLabel,
            toSettlement: _destinationPlace!.displayLabel,
            fromPlaceId: _departurePlace!.placeId,
            toPlaceId: _destinationPlace!.placeId,
            fromCoords: _departurePlace!.coords,
            toCoords: _destinationPlace!.coords,
            stopsGeo: stopsGeo,
            vehicleId: widget.draft.selectedVehicle?.id,
            intermediateStops: stopsGeo.map((s) => s.displayLabel).toList(),
            departureAt: depAt,
            arrivalAt: arrAt,
            priceRub: widget.draft.basePrice.round().clamp(0, 100000),
            boardingMinPriceRub:
                widget.draft.boardingMinPrice.round().clamp(0, 100000),
            seatsTotal: widget.draft.passengerSeats.clamp(1, 60),
            vehicleType:
                widget.draft.vehicleType == TripVehicleType.bus ? 'bus' : 'car',
            allowsLuggage: widget.draft.allowsLuggage,
            allowsPets: widget.draft.allowsPets,
            hasChildSeat: widget.draft.hasChildSeat,
            allowsParcel: widget.draft.allowsParcel,
            parcelSizes: widget.draft.selectedParcelSizes
                .map((e) => e.name.toUpperCase())
                .toList(),
            bookingMode:
                widget.draft.bookingType == BookingApprovalType.instant
                    ? 'instant'
                    : 'standard',
          );

      ref.invalidate(myDriverTripsProvider);
      ref.invalidate(tripsSearchProvider);

      widget.draft.isRoundTrip = true;
      widget.draft.returnDepartureDate = _returnDate;
      widget.draft.returnDepartureTime = _returnDepartureTime;
      widget.draft.returnArrivalTime = _returnArrivalTime;
      widget.draft.publishedTripsToday = 2;

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => DriverTripPublishedScreen(draft: widget.draft),
        ),
        (route) => route.isFirst,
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

  @override
  Widget build(BuildContext context) {
    final basePrice = widget.draft.basePrice.toInt();
    final commission = widget.draft.commissionAmount.toInt();
    final earnings = widget.draft.driverEarnings.toInt();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Back button 40x40 circle
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const ShapeDecoration(
                            color: Colors.white,
                            shape: CircleBorder(),
                          ),
                          child: const Icon(
                            Icons.chevron_left_rounded,
                            color: Color(0xFF0C0C0C),
                            size: 26,
                          ),
                        ),
                      ),
                    ),

                    // Title
                    const Expanded(
                      child: Text(
                        'Обратное направление',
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

                    // Spacer for symmetry
                    const SizedBox(width: 56),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Pricing Summary Cards
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: ShapeDecoration(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                    width: 1,
                                    color: Color(0xFFE4E5E6),
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Общая стоимость',
                                    style: TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 13,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w400,
                                      height: 1.38,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$basePrice ₽',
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
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: ShapeDecoration(
                                color: Colors.white,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                    width: 1,
                                    color: Color(0xFFE4E5E6),
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Комиссия',
                                    style: TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 13,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w400,
                                      height: 1.38,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$commission ₽',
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
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Card: Вы получите
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: const BorderSide(
                              width: 1,
                              color: Color(0xFFE4E5E6),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Вы получите',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                            Text(
                              '$earnings ₽',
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
                      if (_isReturnTooEarly) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Обратный выезд не может быть раньше прибытия основной поездки.',
                          style: TextStyle(
                            color: Color(0xFFEB4244),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Section: Маршрут
                      const Text(
                        'Маршрут',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left route indicator with dashed connector
                            Padding(
                              padding: const EdgeInsets.only(top: 21, right: 12),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Top point: square
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: ShapeDecoration(
                                      color: const Color(0xFF0C0C0C),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                  // Intermediate stops points
                                  for (int i = 0;
                                      i < _intermediateStops.length;
                                      i++) ...[
                                    _buildDashedLine(height: 42),
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: const ShapeDecoration(
                                        color: Color(0xFF0C0C0C),
                                        shape: CircleBorder(),
                                      ),
                                    ),
                                  ],
                                  // Bottom dashed line & destination square
                                  _buildDashedLine(height: 42),
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                          width: 2,
                                          color: Color(0xFF0C0C0C),
                                        ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Right fields list
                            Expanded(
                              child: Column(
                                children: [
                                  // Point 1: Departure
                                  _buildRouteField(
                                    label: 'Точка посадки',
                                    value: _departurePlace?.displayLabel ?? '',
                                    showBottomDivider: true,
                                    onTap: () => _pickRoutePlace(
                                      hintText: 'Точка посадки (город/адрес)',
                                      initial: _departurePlace,
                                      onPicked: (p) => _departurePlace = p,
                                    ),
                                    onClear: () {
                                      setState(() {
                                        _departurePlace = null;
                                      });
                                    },
                                  ),

                                  // Intermediate stops
                                  for (int i = 0;
                                      i < _intermediateStopPlaces.length;
                                      i++) ...[
                                    _buildRouteField(
                                      label: 'Точка посадки',
                                      value: _intermediateStopPlaces[i]
                                              ?.displayLabel ??
                                          '',
                                      showBottomDivider: true,
                                      onTap: () => _pickRoutePlace(
                                        hintText: 'Остановка',
                                        initial: _intermediateStopPlaces[i],
                                        onPicked: (p) =>
                                            _intermediateStopPlaces[i] = p,
                                      ),
                                      onClear: () {
                                        setState(() {
                                          _intermediateStopPlaces.removeAt(i);
                                        });
                                      },
                                    ),
                                  ],

                                  // Point 2: Destination
                                  _buildRouteField(
                                    label: 'Пункт назначения',
                                    value:
                                        _destinationPlace?.displayLabel ?? '',
                                    showBottomDivider: false,
                                    onTap: () => _pickRoutePlace(
                                      hintText:
                                          'Пункт назначения (город/адрес)',
                                      initial: _destinationPlace,
                                      onPicked: (p) => _destinationPlace = p,
                                    ),
                                    onClear: () {
                                      setState(() {
                                        _destinationPlace = null;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_isReturnTooEarly) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Обратный выезд не может быть раньше прибытия основной поездки.',
                          style: TextStyle(
                            color: Color(0xFFEB4244),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Section: Дата и время выезда
                      const Text(
                        'Дата и время выезда',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          children: [
                            // Date field
                            Expanded(
                              child: InkWell(
                                onTap: _showDatePickerBottomSheet,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 52,
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        width: 1,
                                        color: Color(0xFFE4E5E6),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (_returnDate != null)
                                              const Text(
                                                'Дата',
                                                style: TextStyle(
                                                  color: Color(0x7F0C0C0C),
                                                  fontSize: 12,
                                                  fontFamily: 'Gilroy',
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.33,
                                                ),
                                              ),
                                            Text(
                                              _returnDate != null
                                                  ? _formatDate(_returnDate!)
                                                  : 'Дата',
                                              style: TextStyle(
                                                color: _returnDate != null
                                                    ? const Color(0xFF0C0C0C)
                                                    : const Color(0x7F0C0C0C),
                                                fontSize: 15,
                                                fontFamily: 'Gilroy',
                                                fontWeight: FontWeight.w400,
                                                height: 1.33,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 18,
                                        color: Color(0x7F0C0C0C),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Time field
                            Expanded(
                              child: InkWell(
                                onTap: () => _showTimePickerBottomSheet(
                                    isArrival: false),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 52,
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        width: 1,
                                        color: Color(0xFFE4E5E6),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (_returnDepartureTime != null)
                                              const Text(
                                                'Время',
                                                style: TextStyle(
                                                  color: Color(0x7F0C0C0C),
                                                  fontSize: 12,
                                                  fontFamily: 'Gilroy',
                                                  fontWeight: FontWeight.w400,
                                                  height: 1.33,
                                                ),
                                              ),
                                            Text(
                                              _returnDepartureTime != null
                                                  ? _formatTime(
                                                      _returnDepartureTime!)
                                                  : 'Время',
                                              style: TextStyle(
                                                color: _returnDepartureTime != null
                                                    ? const Color(0xFF0C0C0C)
                                                    : const Color(0x7F0C0C0C),
                                                fontSize: 15,
                                                fontFamily: 'Gilroy',
                                                fontWeight: FontWeight.w400,
                                                height: 1.33,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 18,
                                        color: Color(0x7F0C0C0C),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_isReturnTooEarly) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Обратный выезд не может быть раньше прибытия основной поездки.',
                          style: TextStyle(
                            color: Color(0xFFEB4244),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),

                      // Section: Примерное время прибытия
                      const Text(
                        'Примерное время прибытия',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: InkWell(
                          onTap: () =>
                              _showTimePickerBottomSheet(isArrival: true),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            height: 52,
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  width: 1,
                                  color: Color(0xFFE4E5E6),
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      if (_returnArrivalTime != null)
                                        const Text(
                                          'Время',
                                          style: TextStyle(
                                            color: Color(0x7F0C0C0C),
                                            fontSize: 12,
                                            fontFamily: 'Gilroy',
                                            fontWeight: FontWeight.w400,
                                            height: 1.33,
                                          ),
                                        ),
                                      Text(
                                        _returnArrivalTime != null
                                            ? _formatTime(_returnArrivalTime!)
                                            : 'Время',
                                        style: TextStyle(
                                          color: _returnArrivalTime != null
                                              ? const Color(0xFF0C0C0C)
                                              : const Color(0x7F0C0C0C),
                                          fontSize: 15,
                                          fontFamily: 'Gilroy',
                                          fontWeight: FontWeight.w400,
                                          height: 1.33,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 18,
                                  color: Color(0x7F0C0C0C),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Action Button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: _isPublishEnabled ? _onPublishReturnTrip : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: ShapeDecoration(
                          color: _isPublishEnabled
                              ? const Color(0xFF1EB74D)
                              : Colors.transparent,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              width: 1,
                              color: _isPublishEnabled
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFFE4E5E6),
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Опубликовать поездку',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _isPublishEnabled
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashedLine({required double height}) {
    return SizedBox(
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          (height / 6).floor(),
          (index) => Container(
            width: 1.5,
            height: 3,
            color: const Color(0xFF0C0C0C),
          ),
        ),
      ),
    );
  }

  Widget _buildRouteField({
    required String label,
    required String value,
    required bool showBottomDivider,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          border: showBottomDivider
              ? const Border(
                  bottom: BorderSide(
                    width: 1,
                    color: Color(0xFFE4E5E6),
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0x7F0C0C0C),
                      fontSize: 12,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                  Text(
                    value.isNotEmpty ? value : 'Выбрать адрес',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: value.isNotEmpty
                          ? const Color(0xFF0C0C0C)
                          : const Color(0x7F0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ],
              ),
            ),
            if (value.isNotEmpty)
              InkWell(
                onTap: onClear,
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.all(4.0),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: Color(0xFF0C0C0C),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
