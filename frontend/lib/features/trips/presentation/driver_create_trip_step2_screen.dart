import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/core/models/geo_place.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step3_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/widgets/passenger_address_picker_sheet.dart';

class DriverCreateTripStep2Screen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverCreateTripStep2Screen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverCreateTripStep2Screen> createState() =>
      _DriverCreateTripStep2ScreenState();
}

class _DriverCreateTripStep2ScreenState
    extends State<DriverCreateTripStep2Screen> {
  GeoPlace? _departurePlace;
  GeoPlace? _destinationPlace;
  final List<GeoPlace?> _stopPlaces = [];

  DateTime? _selectedDate;
  TimeOfDay? _departureTime;
  TimeOfDay? _arrivalTime;
  int _seatsCount = 0;

  @override
  void initState() {
    super.initState();
    _departurePlace = widget.draft.departurePlace;
    _destinationPlace = widget.draft.destinationPlace;
    if (widget.draft.intermediateStopPlaces.isNotEmpty) {
      _stopPlaces.addAll(widget.draft.intermediateStopPlaces);
    }
    _selectedDate = widget.draft.departureDate;
    _departureTime = widget.draft.departureTime;
    _arrivalTime = widget.draft.arrivalTime;
    _seatsCount = widget.draft.passengerSeats;
  }

  DateTime? get _combinedDepartureDateTime {
    if (_selectedDate == null || _departureTime == null) return null;
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _departureTime!.hour,
      _departureTime!.minute,
    );
  }

  bool get _isDepartureInPast {
    final dt = _combinedDepartureDateTime;
    if (dt == null) return false;
    return dt.isBefore(DateTime.now().add(const Duration(minutes: 1)));
  }

  bool get _hasAllStopsPicked => _stopPlaces.every((p) => p != null);

  bool get _canProceed =>
      _departurePlace != null &&
      _destinationPlace != null &&
      _hasAllStopsPicked &&
      _selectedDate != null &&
      _departureTime != null &&
      _arrivalTime != null &&
      _seatsCount > 0 &&
      !_isDepartureInPast;

  Future<void> _pickDeparturePlace() async {
    final picked = await showPlacePickerSheet(
      context,
      initialQuery: _departurePlace?.title ?? '',
      hintText: 'Откуда (город или адрес)',
    );
    if (picked != null && mounted) {
      setState(() => _departurePlace = picked);
    }
  }

  Future<void> _pickDestinationPlace() async {
    final picked = await showPlacePickerSheet(
      context,
      initialQuery: _destinationPlace?.title ?? '',
      hintText: 'Куда (город или адрес)',
    );
    if (picked != null && mounted) {
      setState(() => _destinationPlace = picked);
    }
  }

  Future<void> _addAndPickStop() async {
    final picked = await showPlacePickerSheet(
      context,
      hintText: 'Промежуточная остановка',
    );
    if (picked != null && mounted) {
      setState(() => _stopPlaces.add(picked));
    }
  }

  Future<void> _pickExistingStop(int index) async {
    final picked = await showPlacePickerSheet(
      context,
      initialQuery: _stopPlaces[index]?.title ?? '',
      hintText: 'Остановка ${index + 1}',
    );
    if (picked != null && mounted) {
      setState(() => _stopPlaces[index] = picked);
    }
  }

  void _removeStop(int index) {
    setState(() => _stopPlaces.removeAt(index));
  }

  void _showDatePickerBottomSheet() {
    final now = DateTime.now();
    final minDay = DateTime(now.year, now.month, now.day);
    final maxDay = minDay.add(const Duration(days: 60));

    DateTime tempSelected = _selectedDate ?? minDay;
    if (tempSelected.isBefore(minDay)) tempSelected = minDay;
    DateTime viewingMonth = DateTime(tempSelected.year, tempSelected.month, 1);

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
              'Декабрь',
            ];
            const weekDays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];

            final firstDayOfMonth = viewingMonth;
            final daysInMonth =
                DateTime(viewingMonth.year, viewingMonth.month + 1, 0).day;
            final startOffset = firstDayOfMonth.weekday - 1;
            final minMonth = DateTime(minDay.year, minDay.month, 1);
            final maxMonth = DateTime(maxDay.year, maxDay.month, 1);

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
                      color: const Color(0xFFCACBCE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Выбрать дату',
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
                  Container(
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
                            Text(
                              '${monthNames[viewingMonth.month - 1]} ${viewingMonth.year}',
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 17,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              children: [
                                InkWell(
                                  onTap: viewingMonth.isAfter(minMonth)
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
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.chevron_left,
                                      size: 22,
                                      color: viewingMonth.isAfter(minMonth)
                                          ? const Color(0xFF0C0C0C)
                                          : const Color(0xFFCACBCE),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: viewingMonth.isBefore(maxMonth)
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
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.chevron_right,
                                      size: 22,
                                      color: viewingMonth.isBefore(maxMonth)
                                          ? const Color(0xFF0C0C0C)
                                          : const Color(0xFFCACBCE),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: weekDays.map((d) {
                            return SizedBox(
                              width: 36,
                              child: Text(
                                d,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF95969C),
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 4,
                          ),
                          itemCount: startOffset + daysInMonth,
                          itemBuilder: (context, index) {
                            if (index < startOffset) {
                              return const SizedBox();
                            }
                            final day = index - startOffset + 1;
                            final date = DateTime(
                              viewingMonth.year,
                              viewingMonth.month,
                              day,
                            );
                            final isSelected = date.year == tempSelected.year &&
                                date.month == tempSelected.month &&
                                date.day == tempSelected.day;

                            final isPast = date.isBefore(minDay);
                            final isTooFar = date.isAfter(maxDay);
                            final isAllowed = !isPast && !isTooFar;

                            return InkWell(
                              onTap: isAllowed
                                  ? () {
                                      setModalState(() {
                                        tempSelected = date;
                                      });
                                    }
                                  : null,
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: isSelected
                                    ? const BoxDecoration(
                                        color: Color(0xFF1EB74D),
                                        shape: BoxShape.circle,
                                      )
                                    : null,
                                child: Text(
                                  '$day',
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : isAllowed
                                            ? const Color(0xFF0C0C0C)
                                            : const Color(0xFFCACBCE),
                                    fontSize: 16,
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
                        setState(() {
                          _selectedDate = tempSelected;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Выбрать дату',
                        style: TextStyle(
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                        ),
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

  void _showTimePickerBottomSheet({required bool isArrival}) {
    final current = isArrival ? _arrivalTime : _departureTime;
    final defaultHour = isArrival
        ? ((_departureTime?.hour ?? DateTime.now().hour) + 2) % 24
        : (DateTime.now().hour + 1) % 24;
    int tempHour = current?.hour ?? defaultHour;
    int tempMinute = (current != null && current.minute >= 30) ? 30 : 0;

    final hourList = List.generate(24, (i) => i);
    final minuteList = [0, 30];

    final hourController =
        FixedExtentScrollController(initialItem: hourList.indexOf(tempHour));
    final minuteController =
        FixedExtentScrollController(initialItem: minuteList.indexOf(tempMinute));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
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
                  color: const Color(0xFFCACBCE),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Выбрать время',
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
              Container(
                width: double.infinity,
                height: 178,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 34,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0x14747480),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 178,
                          child: CupertinoPicker(
                            scrollController: hourController,
                            itemExtent: 34,
                            selectionOverlay: const SizedBox(),
                            onSelectedItemChanged: (idx) {
                              tempHour = hourList[idx];
                            },
                            children: hourList.map((h) {
                              return Center(
                                child: Text(
                                  '$h',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 22,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 80,
                          height: 178,
                          child: CupertinoPicker(
                            scrollController: minuteController,
                            itemExtent: 34,
                            selectionOverlay: const SizedBox(),
                            onSelectedItemChanged: (idx) {
                              tempMinute = minuteList[idx];
                            },
                            children: minuteList.map((m) {
                              return Center(
                                child: Text(
                                  m == 0 ? '00' : '30',
                                  style: const TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 22,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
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
                    final picked = TimeOfDay(hour: tempHour, minute: tempMinute);
                    setState(() {
                      if (isArrival) {
                        _arrivalTime = picked;
                      } else {
                        _departureTime = picked;
                      }
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Выбрать время',
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _onNext() {
    if (!_canProceed) return;

    final validStops = _stopPlaces.whereType<GeoPlace>().toList();
    widget.draft.departurePlace = _departurePlace;
    widget.draft.destinationPlace = _destinationPlace;
    widget.draft.intermediateStopPlaces = List<GeoPlace?>.from(validStops);
    widget.draft.departurePoint = _departurePlace!.displayLabel;
    widget.draft.destinationPoint = _destinationPlace!.displayLabel;
    widget.draft.intermediateStops =
        validStops.map((s) => s.displayLabel).toList();
    widget.draft.departureDate = _selectedDate;
    widget.draft.departureTime = _departureTime;
    widget.draft.arrivalTime = _arrivalTime;
    widget.draft.passengerSeats = _seatsCount;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DriverCreateTripStep3Screen(draft: widget.draft),
      ),
    );
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '';
    final minuteStr = time.minute == 0 ? '00' : '${time.minute}';
    return '${time.hour}:$minuteStr';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d.$m.${date.year}';
  }

  Widget _buildPlaceTapField({
    required GeoPlace? place,
    required String activeLabel,
    required String hintText,
    required VoidCallback onTap,
    VoidCallback? onClear,
    bool showDivider = true,
  }) {
    final hasValue = place != null;

    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(
                  bottom: BorderSide(
                    color: Color(0xFFE4E5E6),
                    width: 1,
                  ),
                )
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasValue)
                    Text(
                      activeLabel,
                      style: const TextStyle(
                        color: Color(0x7F0C0C0C),
                        fontSize: 12,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                        height: 1.33,
                      ),
                    ),
                  Text(
                    hasValue ? place.displayLabel : hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: hasValue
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
            if (onClear != null && (hasValue || activeLabel == 'Остановка'))
              GestureDetector(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(left: 6, right: 2),
                  child: Icon(
                    Icons.close,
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

  Widget _buildDashedConnector() {
    return SizedBox(
      width: 10,
      height: 42,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          5,
          (_) => Container(
            width: 1.5,
            height: 4,
            color: const Color(0xFF0C0C0C),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxSeats = _draftMaxSeats(widget.draft.vehicleType);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header matching Figma
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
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
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 2 из 6',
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

                      // Section 1: Маршрут (без самодеятельного блока сохранённых маршрутов)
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
                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 21, right: 12),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0C0C0C),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      for (int i = 0;
                                          i < _stopPlaces.length;
                                          i++) ...[
                                        _buildDashedConnector(),
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF0C0C0C),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                      _buildDashedConnector(),
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: const Color(0xFF0C0C0C),
                                            width: 2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      _buildPlaceTapField(
                                        place: _departurePlace,
                                        activeLabel: 'Откуда',
                                        hintText: 'Откуда',
                                        onTap: _pickDeparturePlace,
                                        onClear: _departurePlace != null
                                            ? () => setState(
                                                  () => _departurePlace = null,
                                                )
                                            : null,
                                      ),
                                      for (int i = 0;
                                          i < _stopPlaces.length;
                                          i++)
                                        _buildPlaceTapField(
                                          place: _stopPlaces[i],
                                          activeLabel: 'Остановка',
                                          hintText: 'Остановка ${i + 1}',
                                          onTap: () => _pickExistingStop(i),
                                          onClear: () => _removeStop(i),
                                        ),
                                      _buildPlaceTapField(
                                        place: _destinationPlace,
                                        activeLabel: 'Куда',
                                        hintText: 'Куда',
                                        showDivider: false,
                                        onTap: _pickDestinationPlace,
                                        onClear: _destinationPlace != null
                                            ? () => setState(
                                                  () => _destinationPlace = null,
                                                )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: _addAndPickStop,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF1EB74D),
                                    width: 1,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add,
                                      size: 14,
                                      color: Color(0xFF1EB74D),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Добавить остановку',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Color(0xFF1EB74D),
                                        fontSize: 12,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w500,
                                        height: 1.33,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section 2: Дата и время выезда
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
                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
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
                                  child: InkWell(
                                    onTap: _showDatePickerBottomSheet,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Color(0xFFE4E5E6),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _selectedDate != null
                                                ? _formatDate(_selectedDate)
                                                : 'Дата',
                                            style: TextStyle(
                                              color: _selectedDate != null
                                                  ? const Color(0xFF0C0C0C)
                                                  : const Color(0x7F0C0C0C),
                                              fontSize: 15,
                                              fontFamily: 'Gilroy',
                                              fontWeight: FontWeight.w400,
                                              height: 1.33,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.calendar_today_outlined,
                                            size: 18,
                                            color: Color(0xFF95969C),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _showTimePickerBottomSheet(
                                        isArrival: false),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: Color(0xFFE4E5E6),
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _departureTime != null
                                                ? _formatTime(_departureTime)
                                                : 'Время',
                                            style: TextStyle(
                                              color: _departureTime != null
                                                  ? const Color(0xFF0C0C0C)
                                                  : const Color(0x7F0C0C0C),
                                              fontSize: 15,
                                              fontFamily: 'Gilroy',
                                              fontWeight: FontWeight.w400,
                                              height: 1.33,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.access_time_rounded,
                                            size: 18,
                                            color: Color(0xFF95969C),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_isDepartureInPast) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Время выезда уже прошло. Выберите будущее время.',
                                style: TextStyle(
                                  color: Color(0xFFEB4244),
                                  fontSize: 12,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section 3: Примерное время прибытия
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
                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: () =>
                              _showTimePickerBottomSheet(isArrival: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: Color(0xFFE4E5E6),
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _arrivalTime != null
                                      ? _formatTime(_arrivalTime)
                                      : 'Время',
                                  style: TextStyle(
                                    color: _arrivalTime != null
                                        ? const Color(0xFF0C0C0C)
                                        : const Color(0x7F0C0C0C),
                                    fontSize: 15,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    height: 1.33,
                                  ),
                                ),
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 18,
                                  color: Color(0xFF95969C),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Section 4: Пассажиры
                      const Text(
                        'Пассажиры',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                                  onTap: () {
                                    if (_seatsCount > 0) {
                                      setState(() => _seatsCount--);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: _seatsCount > 0
                                          ? const Color(0xFF0C0C0C)
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: const Color(0xFFE4E5E6),
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        Icons.remove,
                                        size: 20,
                                        color: _seatsCount > 0
                                            ? Colors.white
                                            : const Color(0xFF95969C),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 44,
                                  child: Text(
                                    '$_seatsCount',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFF0C0C0C),
                                      fontSize: 17,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    if (_seatsCount < maxSeats) {
                                      setState(() => _seatsCount++);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: _seatsCount < maxSeats
                                          ? const Color(0xFF0C0C0C)
                                          : const Color(0xFFE4E5E6),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.add,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Button "Далее"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F2F3),
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFFE4E5E6),
                      width: 1,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canProceed
                          ? const Color(0xFF1EB74D)
                          : const Color(0xFFF1F2F3),
                      foregroundColor: _canProceed
                          ? Colors.white
                          : const Color(0x7F0C0C0C),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      side: BorderSide(
                        color: _canProceed
                            ? const Color(0xFF1EB74D)
                            : const Color(0xFFE4E5E6),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _canProceed ? _onNext : null,
                    child: Text(
                      'Далее',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        color: _canProceed
                            ? Colors.white
                            : const Color(0x7F0C0C0C),
                        height: 1.33,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _draftMaxSeats(TripVehicleType type) =>
      type == TripVehicleType.bus ? 50 : 8;
}
