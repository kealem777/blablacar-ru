import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step3_screen.dart';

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
  final TextEditingController _departureController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final List<TextEditingController> _stopControllers = [];

  final FocusNode _departureFocus = FocusNode();
  final FocusNode _destinationFocus = FocusNode();
  final List<FocusNode> _stopFocusNodes = [];

  DateTime? _selectedDate;
  TimeOfDay? _departureTime;
  TimeOfDay? _arrivalTime;
  int _seatsCount = 3;

  @override
  void initState() {
    super.initState();
    _departureController.text = widget.draft.departurePoint;
    _destinationController.text = widget.draft.destinationPoint;
    _selectedDate = widget.draft.departureDate ?? DateTime.now();
    _departureTime =
        widget.draft.departureTime ?? const TimeOfDay(hour: 8, minute: 0);
    _arrivalTime = widget.draft.arrivalTime ?? const TimeOfDay(hour: 8, minute: 0);
    _seatsCount =
        widget.draft.passengerSeats > 0 ? widget.draft.passengerSeats : 3;

    for (var stop in widget.draft.intermediateStops) {
      _stopControllers.add(TextEditingController(text: stop));
      _stopFocusNodes.add(FocusNode());
    }

    _departureFocus.addListener(() => setState(() {}));
    _destinationFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _departureController.dispose();
    _destinationController.dispose();
    _departureFocus.dispose();
    _destinationFocus.dispose();
    for (var c in _stopControllers) {
      c.dispose();
    }
    for (var f in _stopFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  bool get _canProceed =>
      _departureController.text.trim().isNotEmpty &&
      _destinationController.text.trim().isNotEmpty &&
      _seatsCount > 0;

  void _addStop() {
    setState(() {
      final ctrl = TextEditingController();
      final focus = FocusNode();
      focus.addListener(() => setState(() {}));
      _stopControllers.add(ctrl);
      _stopFocusNodes.add(focus);
    });
  }

  void _removeStop(int index) {
    setState(() {
      _stopControllers[index].dispose();
      _stopControllers.removeAt(index);
      _stopFocusNodes[index].dispose();
      _stopFocusNodes.removeAt(index);
    });
  }

  void _selectSavedRoute(String from, String to) {
    setState(() {
      _departureController.text = from;
      _destinationController.text = to;
    });
  }

  // BottomSheet: Выбрать дату (Заказ 6)
  void _showDatePickerBottomSheet() {
    final now = DateTime.now();
    DateTime tempSelected = _selectedDate ?? now;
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
                            Row(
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
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 18,
                                  color: Color(0xFF0C0C0C),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      viewingMonth = DateTime(
                                          viewingMonth.year,
                                          viewingMonth.month - 1,
                                          1);
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.chevron_left,
                                      size: 22,
                                      color: Color(0xFF0C0C0C),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      viewingMonth = DateTime(
                                          viewingMonth.year,
                                          viewingMonth.month + 1,
                                          1);
                                    });
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.chevron_right,
                                      size: 22,
                                      color: Color(0xFF0C0C0C),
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
                                viewingMonth.year, viewingMonth.month, day);
                            final isSelected = date.year == tempSelected.year &&
                                date.month == tempSelected.month &&
                                date.day == tempSelected.day;

                            final isPast = date.isBefore(
                                DateTime(now.year, now.month, now.day));
                            final isTooFar = date.isAfter(DateTime(
                                    now.year, now.month, now.day)
                                .add(const Duration(days: 3)));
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
                                    fontFamily: 'SF Pro',
                                    fontWeight: isSelected
                                        ? FontWeight.w600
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

  // BottomSheet: Выбрать время (Заказ 7) - выбор времени кратно 30 мин
  void _showTimePickerBottomSheet({required bool isArrival}) {
    final current = isArrival ? _arrivalTime : _departureTime;
    int tempHour = current?.hour ?? 8;
    int tempMinute = (current != null && current.minute >= 30) ? 30 : 0;

    final hourList = List.generate(24, (i) => i);
    final minuteList = [0, 30];

    final hourInitIndex = hourList.indexOf(tempHour);
    final minuteInitIndex = minuteList.indexOf(tempMinute);

    final hourController =
        FixedExtentScrollController(initialItem: hourInitIndex >= 0 ? hourInitIndex : 8);
    final minuteController =
        FixedExtentScrollController(initialItem: minuteInitIndex >= 0 ? minuteInitIndex : 0);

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

                  // Drum Wheel Picker matching Figma (Заказ 7)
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
                        // Selected highlight row
                        Container(
                          width: double.infinity,
                          height: 34,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: const Color(0x14747480),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        // Wheel Pickers for Hour & Minute
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Hour Wheel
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
                                        fontFamily: 'SF Pro Display',
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 2.35,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Minute Wheel (00, 30 per spec)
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
                                        fontFamily: 'SF Pro Display',
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 2.35,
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

                  // Button "Выбрать время"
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
      },
    );
  }

  void _onNext() {
    widget.draft.departurePoint = _departureController.text.trim();
    widget.draft.destinationPoint = _destinationController.text.trim();
    widget.draft.intermediateStops = _stopControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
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

  // Format matching Figma "04.06.2026"
  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d.$m.${date.year}';
  }

  Widget _buildField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String activeLabel,
    required String hintText,
    required VoidCallback onChanged,
    required VoidCallback onClear,
  }) {
    final hasText = controller.text.isNotEmpty;
    final isFocused = focusNode.hasFocus;
    final showFloatingLabel = hasText || isFocused;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isFocused ? const Color(0xFF0C0C0C) : const Color(0xFFE4E5E6),
            width: isFocused ? 1.5 : 1.0,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showFloatingLabel)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      activeLabel,
                      style: TextStyle(
                        color: isFocused
                            ? const Color(0xFF0C0C0C)
                            : const Color(0x7F0C0C0C),
                        fontSize: 12,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                        height: 1.33,
                      ),
                    ),
                  ),
                TextField(
                  controller: controller,
                  focusNode: focusNode,
                  cursorColor: const Color(0xFF0C0C0C),
                  cursorWidth: 1.5,
                  cursorRadius: const Radius.circular(1),
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                  decoration: InputDecoration(
                    hintText: showFloatingLabel ? null : hintText,
                    hintStyle: const TextStyle(
                      color: Color(0x7F0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ],
            ),
          ),
          if (hasText)
            GestureDetector(
              onTap: onClear,
              child: const Padding(
                padding: EdgeInsets.only(left: 4, right: 2),
                child: Icon(
                  Icons.close,
                  size: 18,
                  color: Color(0xFF0C0C0C),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header matching Figma: round back button + "Новый заказ"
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
                            color: Color(0xFF1EB74D),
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
                      // Step Indicator: "Шаг 2 из 4"
                      Align(
                        alignment: Alignment.centerRight,
                        child: const Text(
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

                      // Section 1: Маршрут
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
                                // Route visual indicator
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 18, right: 12),
                                  child: Column(
                                    children: [
                                      // Start: Black square
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0C0C0C),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      Container(
                                        width: 1.5,
                                        height: 38,
                                        color: const Color(0xFFCACBCE),
                                      ),
                                      // Intermediate stops dots if present
                                      for (int i = 0;
                                          i < _stopControllers.length;
                                          i++) ...[
                                        Container(
                                          width: 10,
                                          height: 10,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF0C0C0C),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        Container(
                                          width: 1.5,
                                          height: 38,
                                          color: const Color(0xFFCACBCE),
                                        ),
                                      ],
                                      // End: Black outlined square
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

                                // Fields column
                                Expanded(
                                  child: Column(
                                    children: [
                                      // Departure field
                                      _buildField(
                                        controller: _departureController,
                                        focusNode: _departureFocus,
                                        activeLabel: 'Точка посадки',
                                        hintText: 'Откуда',
                                        onChanged: () => setState(() {}),
                                        onClear: () {
                                          _departureController.clear();
                                          setState(() {});
                                        },
                                      ),
                                      const SizedBox(height: 8),

                                      // Intermediate stops
                                      for (int i = 0;
                                          i < _stopControllers.length;
                                          i++) ...[
                                        _buildField(
                                          controller: _stopControllers[i],
                                          focusNode: _stopFocusNodes[i],
                                          activeLabel: 'Точка посадки',
                                          hintText: 'Остановка ${i + 1}',
                                          onChanged: () => setState(() {}),
                                          onClear: () => _removeStop(i),
                                        ),
                                        const SizedBox(height: 8),
                                      ],

                                      // Destination field
                                      _buildField(
                                        controller: _destinationController,
                                        focusNode: _destinationFocus,
                                        activeLabel: 'Пункт назначения',
                                        hintText: 'Пункт назначения',
                                        onChanged: () => setState(() {}),
                                        onClear: () {
                                          _destinationController.clear();
                                          setState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // "+ Добавить остановку" Button
                            InkWell(
                              onTap: _addStop,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xFF1EB74D),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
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
                        child: Row(
                          children: [
                            // Date field
                            Expanded(
                              child: InkWell(
                                onTap: _showDatePickerBottomSheet,
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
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
                            // Time field
                            Expanded(
                              child: InkWell(
                                onTap: () => _showTimePickerBottomSheet(
                                    isArrival: false),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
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
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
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
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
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
                                      borderRadius:
                                          BorderRadius.circular(12),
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
                                // Plus button
                                InkWell(
                                  onTap: () {
                                    if (_seatsCount < 8) {
                                      setState(() => _seatsCount++);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0C0C0C),
                                      borderRadius:
                                          BorderRadius.circular(12),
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

                      const SizedBox(height: 16),

                      // Section 5: Мои сохранённые маршруты
                      const Text(
                        'Мои сохранённые маршруты',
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
                          children: [
                            // Saved route 1: Минск → Брест
                            InkWell(
                              onTap: () => _selectSavedRoute(
                                  'Минск, пр. Победителей 1',
                                  'Брест, автовокзал'),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE4E5E6),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFF3F3F3),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.near_me_outlined,
                                            size: 16,
                                            color: Color(0xFF0C0C0C),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Text(
                                          'Минск → Брест',
                                          style: TextStyle(
                                            color: Color(0xFF0C0C0C),
                                            fontSize: 15,
                                            fontFamily: 'Gilroy',
                                            fontWeight: FontWeight.w600,
                                            height: 1.33,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: Color(0xFF95969C),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Saved route 2: Минск → Гомель
                            InkWell(
                              onTap: () => _selectSavedRoute(
                                  'Минск, ул. Комсомольская', 'Гомель, вокзал'),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFE4E5E6),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 32,
                                          height: 32,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFF3F3F3),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.near_me_outlined,
                                            size: 16,
                                            color: Color(0xFF0C0C0C),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Text(
                                          'Минск → Гомель',
                                          style: TextStyle(
                                            color: Color(0xFF0C0C0C),
                                            fontSize: 15,
                                            fontFamily: 'Gilroy',
                                            fontWeight: FontWeight.w600,
                                            height: 1.33,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 20,
                                      color: Color(0xFF95969C),
                                    ),
                                  ],
                                ),
                              ),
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
              if (bottomInset == 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  decoration: const BoxDecoration(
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
}
