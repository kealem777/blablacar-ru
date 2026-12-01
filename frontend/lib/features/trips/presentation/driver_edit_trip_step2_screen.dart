import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_my_orders_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_edit_trip_price_screen.dart';

class DriverEditTripStep2Screen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverEditTripStep2Screen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverEditTripStep2Screen> createState() =>
      _DriverEditTripStep2ScreenState();
}

class _DriverEditTripStep2ScreenState extends State<DriverEditTripStep2Screen> {
  late String _departurePoint;
  late String _destinationPoint;
  late List<String> _intermediateStops;

  late DateTime _selectedDate;
  late TimeOfDay _departureTime;
  late TimeOfDay _arrivalTime;
  late int _passengerSeats;

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _departurePoint = widget.draft.departurePoint.isNotEmpty
        ? widget.draft.departurePoint
        : 'Победителей 1, Минск';

    _destinationPoint = widget.draft.destinationPoint.isNotEmpty
        ? widget.draft.destinationPoint
        : 'Рынок местный, Могилев';

    _intermediateStops = widget.draft.intermediateStops.isNotEmpty
        ? List.from(widget.draft.intermediateStops)
        : ['Комсомонавтов 13, Минск'];

    _selectedDate =
        widget.draft.departureDate ?? DateTime(2026, 6, 4);
    _departureTime =
        widget.draft.departureTime ?? const TimeOfDay(hour: 8, minute: 0);
    _arrivalTime =
        widget.draft.arrivalTime ?? const TimeOfDay(hour: 8, minute: 0);
    _passengerSeats =
        widget.draft.passengerSeats > 0 ? widget.draft.passengerSeats : 3;
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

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

  void _addIntermediateStop() {
    showDialog(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController();
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Добавить остановку',
            style: TextStyle(
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Улица, дом или город',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE4E5E6)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF1EB74D), width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена', style: TextStyle(color: Color(0xFF95969C))),
            ),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    _intermediateStops.add(text);
                    _markChanged();
                  });
                }
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1EB74D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Добавить', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showDatePickerBottomSheet() {
    DateTime tempSelected = _selectedDate;
    DateTime viewingMonth = DateTime(tempSelected.year, tempSelected.month, 1);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final monthNames = [
              'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
              'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'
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
                        _selectedDate = tempSelected;
                        _markChanged();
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

  void _showTimePickerBottomSheet({required bool isArrival}) {
    final current = isArrival ? _arrivalTime : _departureTime;
    int tempHour = current.hour;
    int tempMinute = current.minute >= 30 ? 30 : 0;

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
                          _arrivalTime =
                              TimeOfDay(hour: tempHour, minute: tempMinute);
                        } else {
                          _departureTime =
                              TimeOfDay(hour: tempHour, minute: tempMinute);
                        }
                        _markChanged();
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

  void _syncDraft() {
    widget.draft.departurePoint = _departurePoint;
    widget.draft.destinationPoint = _destinationPoint;
    widget.draft.intermediateStops = List.from(_intermediateStops);
    widget.draft.departureDate = _selectedDate;
    widget.draft.departureTime = _departureTime;
    widget.draft.arrivalTime = _arrivalTime;
    widget.draft.passengerSeats = _passengerSeats;
  }

  void _saveChanges() {
    _syncDraft();

    setState(() {
      _hasChanges = false;
    });

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => DriverMyOrdersScreen(
            showSavedToast: true,
            draft: widget.draft,
          ),
        ),
      );
    }
  }

  Future<void> _onNext() async {
    _syncDraft();
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DriverEditTripPriceScreen(
          draft: widget.draft,
        ),
      ),
    );
    if (updated == true && mounted) {
      setState(() {
        _hasChanges = true;
      });
    }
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
                        'Изменение заказа',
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
                      // Step indicator: "Шаг 2 из 4"
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 2 из 4',
                          textAlign: TextAlign.right,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Left route indicator with dashed connector
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 21, right: 12),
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
                                            borderRadius:
                                                BorderRadius.circular(2),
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
                                            borderRadius:
                                                BorderRadius.circular(2),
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
                                            _markChanged();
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
                                              _markChanged();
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
                                            _markChanged();
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Button: "+ Добавить остановку"
                            InkWell(
                              onTap: _addIntermediateStop,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                      width: 1,
                                      color: Color(0xFF1EB74D),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.add_rounded,
                                      size: 16,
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
                                              _formatDate(_selectedDate),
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
                                              _formatTime(_departureTime),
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
                                        _formatTime(_arrivalTime),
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
                      const SizedBox(height: 20),

                      // Section: Пассажиры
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
                                // Minus button
                                InkWell(
                                  onTap: () {
                                    if (_passengerSeats > 1) {
                                      setState(() {
                                        _passengerSeats--;
                                        _markChanged();
                                      });
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                          width: 1,
                                          color: Color(0xFFE4E5E6),
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF0C0C0C),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.remove_rounded,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 48,
                                  child: Text(
                                    '$_passengerSeats',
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
                                // Plus button
                                InkWell(
                                  onTap: () {
                                    final maxSeats = widget.draft.vehicleType ==
                                            TripVehicleType.bus
                                        ? 50
                                        : 8;
                                    if (_passengerSeats < maxSeats) {
                                      setState(() {
                                        _passengerSeats++;
                                        _markChanged();
                                      });
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: ShapeDecoration(
                                      shape: RoundedRectangleBorder(
                                        side: const BorderSide(
                                          width: 1,
                                          color: Color(0xFFE4E5E6),
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF0C0C0C),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.add_rounded,
                                          size: 16,
                                          color: Colors.white,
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
                      const SizedBox(height: 20),

                      // Button: "Изменить стоимость"
                      InkWell(
                        onTap: _onNext,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: ShapeDecoration(
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(
                                width: 1,
                                color: Color(0xFF1EB74D),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Изменить стоимость',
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
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Actions: "Сохранить" and "Далее"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // Button 1: "Сохранить" (disabled grey when no changes, green when changed)
                        Expanded(
                          child: InkWell(
                            onTap: _hasChanges ? _saveChanges : null,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 1,
                                    color: _hasChanges
                                        ? const Color(0xFF1EB74D)
                                        : const Color(0xFFE4E5E6),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Сохранить',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _hasChanges
                                      ? const Color(0xFF1EB74D)
                                      : const Color(0xFF95969C),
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

                        // Button 2: "Далее"
                        Expanded(
                          child: InkWell(
                            onTap: _onNext,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: 48,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: const Color(0xFF1EB74D),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Далее',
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
