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

  int get _luggageFee => widget.trip.luggagePrice ?? 150;
  int get _petsFee => widget.trip.petsPrice ?? 150;
  int get _childSeatFee => widget.trip.childSeatPrice ?? 150;

  int get _extrasTotal =>
      (_childSeat && widget.trip.hasChildSeat ? _childSeatFee : 0) +
      (_luggage && widget.trip.allowsLuggage ? _luggageFee : 0) +
      (_pets && widget.trip.allowsPets ? _petsFee : 0);

  int get _totalPrice =>
      (widget.trip.totalPrice.round() * _passengersCount) + _extrasTotal;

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
                'Бронирование места',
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
              padding: const EdgeInsets.only(bottom: 28),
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

                  // Section: Доп. услуги (показываем только доступные для этого рейса)
                  if (widget.trip.hasChildSeat ||
                      widget.trip.allowsLuggage ||
                      widget.trip.allowsPets) ...[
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
                          if (widget.trip.hasChildSeat)
                            _buildServiceSwitchRow(
                              icon: Icons.child_care_rounded,
                              title: 'Детское кресло',
                              subtitle: 'Бустер или автокресло',
                              price: _childSeatFee,
                              value: _childSeat,
                              onChanged: (v) => setState(() => _childSeat = v),
                              showDivider: widget.trip.allowsLuggage ||
                                  widget.trip.allowsPets,
                            ),
                          if (widget.trip.allowsLuggage)
                            _buildServiceSwitchRow(
                              icon: Icons.work_rounded,
                              title: 'Багаж',
                              subtitle: 'Большой чемодан',
                              price: _luggageFee,
                              value: _luggage,
                              onChanged: (v) => setState(() => _luggage = v),
                              showDivider: widget.trip.allowsPets,
                            ),
                          if (widget.trip.allowsPets)
                            _buildServiceSwitchRow(
                              icon: Icons.pets_rounded,
                              title: 'Животные',
                              subtitle: 'В переноске или на коленях',
                              price: _petsFee,
                              value: _pets,
                              onChanged: (v) => setState(() => _pets = v),
                              showDivider: false,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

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
                  const SizedBox(height: 14),

                  // Total summary card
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
                              'Места ($_passengersCount × ${widget.trip.totalPrice.round()} ₽)',
                              style: const TextStyle(
                                color: Color(0xFF61636B),
                                fontSize: 14,
                                fontFamily: 'Gilroy',
                              ),
                            ),
                            Text(
                              '${widget.trip.totalPrice.round() * _passengersCount} ₽',
                              style: const TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 14,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        if (_extrasTotal > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Доп. услуги',
                                style: TextStyle(
                                  color: Color(0xFF61636B),
                                  fontSize: 14,
                                  fontFamily: 'Gilroy',
                                ),
                              ),
                              Text(
                                '+$_extrasTotal ₽',
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 14,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Divider(height: 1, color: Color(0xFFE4E5E6)),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Итого',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 16,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '$_totalPrice ₽',
                              style: const TextStyle(
                                color: Color(0xFF1EB74D),
                                fontSize: 17,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w700,
                              ),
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
                      childSeat: _childSeat && widget.trip.hasChildSeat,
                      luggage: _luggage && widget.trip.allowsLuggage,
                      pets: _pets && widget.trip.allowsPets,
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
                child: Text(
                  'Отправить заявку • $_totalPrice ₽',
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
    required int price,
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
          Text(
            '+$price ₽',
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 14,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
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
                    : const Color(0xFFE4E5E6),
                border: Border.all(
                  color: value
                      ? const Color(0xFF1EB74D)
                      : const Color(0xFFD5D7DB),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(75),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 17,
                height: 17,
                decoration: const BoxDecoration(
                  color: Colors.white,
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
