import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_trip_published_screen.dart';

class DriverReturnTripScreen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverReturnTripScreen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverReturnTripScreen> createState() => _DriverReturnTripScreenState();
}

class _DriverReturnTripScreenState extends State<DriverReturnTripScreen> {
  late String _departurePoint;
  late String _destinationPoint;
  late List<String> _intermediateStops;

  DateTime? _returnDate;
  TimeOfDay? _returnDepartureTime;
  TimeOfDay? _returnArrivalTime;

  @override
  void initState() {
    super.initState();
    // Default reversed route matching Figma mockup
    _departurePoint = widget.draft.destinationPoint.isNotEmpty
        ? widget.draft.destinationPoint
        : 'Рынок местный, Могилев';

    _destinationPoint = widget.draft.departurePoint.isNotEmpty
        ? widget.draft.departurePoint
        : 'Победителей 1, Минск';

    _intermediateStops = widget.draft.intermediateStops.isNotEmpty
        ? widget.draft.intermediateStops.reversed.toList()
        : ['Комсомонавтов 13, Минск'];

    // Default dates & times matching Figma filled state (14.06.2026, 8:00)
    _returnDate = widget.draft.returnDepartureDate ?? DateTime(2026, 6, 14);
    _returnDepartureTime =
        widget.draft.returnDepartureTime ?? const TimeOfDay(hour: 8, minute: 0);
    _returnArrivalTime =
        widget.draft.returnArrivalTime ?? const TimeOfDay(hour: 8, minute: 0);
  }

  bool get _isPublishEnabled =>
      _departurePoint.isNotEmpty &&
      _destinationPoint.isNotEmpty &&
      _returnDate != null &&
      _returnDepartureTime != null;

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

  // BottomSheet: Выбрать дату
  void _showDatePickerBottomSheet() {
    final now = DateTime.now();
    DateTime tempSelected = _returnDate ?? now.add(const Duration(days: 1));
    DateTime viewingMonth = DateTime(tempSelected.year, tempSelected.month, 1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final monthNames = [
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
            final weekDays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];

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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                                  icon: const Icon(Icons.chevron_left),
                                  onPressed: () {
                                    setModalState(() {
                                      viewingMonth = DateTime(
                                        viewingMonth.year,
                                        viewingMonth.month - 1,
                                        1,
                                      );
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.chevron_right),
                                  onPressed: () {
                                    setModalState(() {
                                      viewingMonth = DateTime(
                                        viewingMonth.year,
                                        viewingMonth.month + 1,
                                        1,
                                      );
                                    });
                                  },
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
                            final isSelected =
                                tempSelected.year == date.year &&
                                    tempSelected.month == date.month &&
                                    tempSelected.day == date.day;

                            return InkWell(
                              onTap: () {
                                setModalState(() {
                                  tempSelected = date;
                                });
                              },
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
                                        : const Color(0xFF0C0C0C),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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

  void _onPublishReturnTrip() {
    if (!_isPublishEnabled) return;

    // Apply return trip details to draft
    widget.draft.isRoundTrip = true;
    widget.draft.returnDepartureDate = _returnDate;
    widget.draft.returnDepartureTime = _returnDepartureTime;
    widget.draft.returnArrivalTime = _returnArrivalTime;
    widget.draft.publishedTripsToday = 2;

    // Navigate to published screen reflecting round trip (Туда 1/1, Обратно 1/1)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => DriverTripPublishedScreen(draft: widget.draft),
      ),
      (route) => route.isFirst,
    );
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
                                    value: _departurePoint,
                                    showBottomDivider: true,
                                    onClear: () {
                                      setState(() {
                                        _departurePoint = '';
                                      });
                                    },
                                  ),

                                  // Intermediate stops
                                  for (int i = 0;
                                      i < _intermediateStops.length;
                                      i++) ...[
                                    _buildRouteField(
                                      label: 'Точка посадки',
                                      value: _intermediateStops[i],
                                      showBottomDivider: true,
                                      onClear: () {
                                        setState(() {
                                          _intermediateStops.removeAt(i);
                                        });
                                      },
                                    ),
                                  ],

                                  // Point 2: Destination
                                  _buildRouteField(
                                    label: 'Пункт назначения',
                                    value: _destinationPoint,
                                    showBottomDivider: false,
                                    onClear: () {
                                      setState(() {
                                        _destinationPoint = '';
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
                    const SizedBox(height: 8),

                    // Home indicator
                    Container(
                      width: 139,
                      height: 5,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: ShapeDecoration(
                        color: const Color(0xFF0C0C0C),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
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
    required VoidCallback onClear,
  }) {
    return Container(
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
                  value.isNotEmpty ? value : 'Не указано',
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
              ],
            ),
          ),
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
    );
  }
}
