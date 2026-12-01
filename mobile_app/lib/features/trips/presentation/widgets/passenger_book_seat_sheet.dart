import 'package:flutter/material.dart';
import '../passenger_trips_screen.dart';

class PassengerSeatBookingResult {
  final String pickupPoint;
  final String dropoffPoint;
  final bool childSeat;
  final bool luggage;
  final bool pets;
  final int passengersCount;

  const PassengerSeatBookingResult({
    required this.pickupPoint,
    required this.dropoffPoint,
    required this.childSeat,
    required this.luggage,
    required this.pets,
    required this.passengersCount,
  });
}

/// BottomSheet: "Откликнуться на заказ" (Passenger Seat Booking)
Future<PassengerSeatBookingResult?> showPassengerBookSeatSheet(
  BuildContext context, {
  required PassengerTripOffer trip,
}) {
  return showModalBottomSheet<PassengerSeatBookingResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x660C0C0C),
    builder: (_) => _PassengerBookSeatSheet(trip: trip),
  );
}

class _PassengerBookSeatSheet extends StatefulWidget {
  final PassengerTripOffer trip;

  const _PassengerBookSeatSheet({required this.trip});

  @override
  State<_PassengerBookSeatSheet> createState() =>
      _PassengerBookSeatSheetState();
}

class _PassengerBookSeatSheetState extends State<_PassengerBookSeatSheet> {
  late final List<String> _allPoints;
  int _pickupIndex = 0;
  late int _dropoffIndex;
  bool _childSeat = false;
  bool _luggage = false;
  bool _pets = false;
  int _passengersCount = 1;

  @override
  void initState() {
    super.initState();
    _allPoints = [
      widget.trip.startPoint,
      ...widget.trip.stops,
      widget.trip.endPoint,
    ];
    _dropoffIndex = _allPoints.length - 1;
  }

  int get _maxPassengers =>
      widget.trip.availableSeats > 0 ? widget.trip.availableSeats : 1;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final safeBottom = MediaQuery.of(context).padding.bottom;

    // Pickup candidates: all points except the final destination
    final pickupIndices =
        List<int>.generate(_allPoints.length - 1, (i) => i);
    // Dropoff candidates: all points strictly after pickupIndex (or all except start)
    final dropoffIndices = List<int>.generate(
      _allPoints.length - 1,
      (i) => i + 1,
    );

    return Container(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.90),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 43,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFCACBCE),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Откликнуться на заказ',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 17,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.29,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section: Точка отправления
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Точка отправления',
                      style: TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.33,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: pickupIndices.asMap().entries.map((entry) {
                        final idx = entry.value;
                        final isLast = entry.key == pickupIndices.length - 1;
                        return Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                          child: _buildRadioRow(
                            label: _allPoints[idx],
                            selected: _pickupIndex == idx,
                            onTap: () {
                              setState(() {
                                _pickupIndex = idx;
                                if (_dropoffIndex <= _pickupIndex) {
                                  _dropoffIndex = _allPoints.length - 1;
                                }
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Section: Конечная точка
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Конечная точка',
                      style: TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.33,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: dropoffIndices.asMap().entries.map((entry) {
                        final idx = entry.value;
                        final isLast = entry.key == dropoffIndices.length - 1;
                        final enabled = idx > _pickupIndex;
                        return Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                          child: Opacity(
                            opacity: enabled ? 1.0 : 0.4,
                            child: _buildRadioRow(
                              label: _allPoints[idx],
                              selected: _dropoffIndex == idx,
                              onTap: enabled
                                  ? () => setState(() => _dropoffIndex = idx)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Section: Доп. услуги
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Доп. услуги',
                      style: TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 13,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w600,
                        height: 1.38,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildServiceSwitchRow(
                          icon: Icons.child_care_rounded,
                          title: 'Детское кресло',
                          subtitle: 'Детское кресло',
                          value: _childSeat,
                          onChanged: (v) => setState(() => _childSeat = v),
                          showDivider: true,
                        ),
                        _buildServiceSwitchRow(
                          icon: Icons.work_rounded,
                          title: 'Багаж',
                          subtitle: 'Большой чемодан',
                          value: _luggage,
                          onChanged: (v) => setState(() => _luggage = v),
                          showDivider: true,
                        ),
                        _buildServiceSwitchRow(
                          icon: Icons.pets_rounded,
                          title: 'Животные',
                          subtitle: 'В переноске или на коленях',
                          value: _pets,
                          onChanged: (v) => setState(() => _pets = v),
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Passenger Counter Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Пассажиров',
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
                            _buildStepperButton(
                              icon: Icons.remove_circle_rounded,
                              enabled: _passengersCount > 1,
                              onTap: () =>
                                  setState(() => _passengersCount -= 1),
                            ),
                            SizedBox(
                              width: 56,
                              child: Text(
                                '$_passengersCount',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            _buildStepperButton(
                              icon: Icons.add_circle_rounded,
                              enabled: _passengersCount < _maxPassengers,
                              onTap: () =>
                                  setState(() => _passengersCount += 1),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky CTA: Отправить заявку
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + safeBottom),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(
                    PassengerSeatBookingResult(
                      pickupPoint: _allPoints[_pickupIndex],
                      dropoffPoint: _allPoints[_dropoffIndex],
                      childSeat: _childSeat,
                      luggage: _luggage,
                      pets: _pets,
                      passengersCount: _passengersCount,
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
                  'Отправить заявку',
                  style: TextStyle(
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
        ],
      ),
    );
  }

  Widget _buildRadioRow({
    required String label,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF1EB74D),
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: selected
                ? Container(
                    width: 11,
                    height: 11,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1EB74D),
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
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
    );
  }

  Widget _buildServiceSwitchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool showDivider,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
              )
            : null,
      ),
      child: Row(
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
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 39,
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              decoration: BoxDecoration(
                color: value
                    ? const Color(0xFF1EB74D)
                    : const Color(0xFFF7F7F8),
                border: Border.all(
                  color: const Color(0xFF1EB74D),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(75),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                  color: value ? Colors.white : const Color(0xFF1EB74D),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepperButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 20,
          color: enabled ? const Color(0xFF0C0C0C) : const Color(0xFF83848A),
        ),
      ),
    );
  }
}
