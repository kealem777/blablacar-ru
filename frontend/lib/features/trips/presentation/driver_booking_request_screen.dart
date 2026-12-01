import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'driver_passenger_profile_screen.dart';

/// Screen for driver to review a passenger's booking request
/// ("Поездка" — Маршрут поездки, Маршрут пассажира, Отклонить / Подтвердить бронь).
/// Returns `true` if confirmed, `false` if rejected, `null` if backed out.
class DriverBookingRequestScreen extends StatefulWidget {
  final String tripStartPoint;
  final List<String> tripStops;
  final String tripEndPoint;
  final String passengerPickup;
  final String passengerDropoff;
  final String departureLabel;
  final String arrivalLabel;
  final int availableSeats;
  final int totalSeats;
  final double pricePerSeat;
  final double commission;
  final String passengerName;
  final String passengerRating;
  final int passengerTripsCount;
  final int requestedSeats;
  final String passengerPhone;

  const DriverBookingRequestScreen({
    super.key,
    this.tripStartPoint = 'Улица Солнечная, дом 1',
    this.tripStops = const [
      'Улица Ленина, дом 5',
      'Улица Пушкина, дом 10',
    ],
    this.tripEndPoint = 'Улица Лунная, дом 2',
    this.passengerPickup = 'Улица Солнечная, дом 1',
    this.passengerDropoff = 'Улица Лунная, дом 2',
    this.departureLabel = '15 мая, 08:00',
    this.arrivalLabel = 'Прибытие ~18:00',
    this.availableSeats = 10,
    this.totalSeats = 24,
    this.pricePerSeat = 600,
    this.commission = 50,
    this.passengerName = 'Виктор О.',
    this.passengerRating = '4.5',
    this.passengerTripsCount = 120,
    this.requestedSeats = 2,
    this.passengerPhone = '+7 000 000 00 00',
  });

  @override
  State<DriverBookingRequestScreen> createState() =>
      _DriverBookingRequestScreenState();
}

class _DriverBookingRequestScreenState
    extends State<DriverBookingRequestScreen> {
  bool _stopsExpanded = true;

  @override
  Widget build(BuildContext context) {
    final driverNet =
        (widget.pricePerSeat - widget.commission).clamp(0, double.infinity);
    final totalTripCost = widget.pricePerSeat * widget.requestedSeats;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 4, bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Top Pricing Summary
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoBox(
                                  title: 'Стоимость',
                                  value: '${widget.pricePerSeat.toInt()} ₽',
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: _buildInfoBox(
                                  title: 'Комиссия',
                                  value: '${widget.commission.toInt()} ₽',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFE4E5E6),
                                width: 1,
                              ),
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
                                  '${driverNet.toInt()} ₽',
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
                    ),
                    const SizedBox(height: 20),

                    // 2. Маршрут поездки
                    _buildSectionTitle('Маршрут поездки'),
                    const SizedBox(height: 12),
                    _buildTripRouteCard(),
                    const SizedBox(height: 12),

                    // 3. Маршрут пассажира
                    _buildSectionTitle('Маршрут пассажира'),
                    const SizedBox(height: 12),
                    _buildPassengerRouteCard(),
                    const SizedBox(height: 12),

                    // 4. Дата и время + Мест для пассажиров
                    _buildDateAndSeatsCard(),
                    const SizedBox(height: 20),

                    // 5. Пассажиры
                    _buildSectionTitle('Пассажиры'),
                    const SizedBox(height: 12),
                    _buildPassengerInfoCard(),
                    const SizedBox(height: 12),

                    // 6. Стоимость поездки
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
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
                            '${totalTripCost.toInt()} ₽',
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
                  ],
                ),
              ),
            ),

            // Sticky bottom action bar: Отклонить бронь / Подтвердить бронь
            Container(
              width: double.infinity,
              color: const Color(0xFFF1F2F3),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF1EB74D),
                          side: const BorderSide(
                            color: Color(0xFF1EB74D),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Отклонить бронь',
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
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1EB74D),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Подтвердить бронь',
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
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: const Color(0xFFF1F2F3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                size: 24,
              ),
            ),
          ),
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
          Container(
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
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF0C0C0C),
          fontSize: 15,
          fontFamily: 'Gilroy',
          fontWeight: FontWeight.w600,
          height: 1.33,
        ),
      ),
    );
  }

  Widget _buildTripRouteCard() {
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
          _buildPointRow(
            indicator: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: const Color(0xFF0C0C0C),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            label: widget.tripStartPoint,
            fontSize: 15,
          ),
          if (widget.tripStops.isNotEmpty) ...[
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
                          '${widget.tripStops.length} ${_pluralStops(widget.tripStops.length)}',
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
            if (_stopsExpanded)
              for (final stop in widget.tripStops) ...[
                _buildDashedConnector(),
                _buildPointRow(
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
                  fontSize: 13,
                ),
              ],
          ],
          _buildDashedConnector(),
          _buildPointRow(
            indicator: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0C0C0C), width: 2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            label: widget.tripEndPoint,
            fontSize: 15,
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerRouteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xFF0C0C0C),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(
                width: 10,
                height: 48,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    6,
                    (_) => Container(
                      width: 1.5,
                      height: 4,
                      color: const Color(0xFF95969C),
                    ),
                  ),
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xFF0C0C0C),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPassengerStopField(
                  label: 'Точка посадки',
                  value: widget.passengerPickup,
                ),
                const SizedBox(height: 8),
                _buildPassengerStopField(
                  label: 'Точка высадки',
                  value: widget.passengerDropoff,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerStopField({
    required String label,
    required String value,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF0C0C0C), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 12,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.33,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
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
  }

  Widget _buildDateAndSeatsCard() {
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
                child: _buildInfoBox(
                  title: 'Дата и время',
                  value: widget.departureLabel,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _buildInfoBox(
                  title: 'Мест для пассажиров',
                  value: '${widget.availableSeats} из ${widget.totalSeats}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 16,
                color: Color(0xFF95969C),
              ),
              const SizedBox(width: 6),
              Text(
                widget.arrivalLabel,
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
        ],
      ),
    );
  }

  Widget _buildPassengerInfoCard() {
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
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DriverPassengerProfileScreen(
                    name: widget.passengerName,
                    phoneNumber: widget.passengerPhone,
                    rating: widget.passengerRating.replaceAll('.', ','),
                    tripsCount: widget.passengerTripsCount,
                    showContactInfo: false,
                    showChatButton: false,
                    pickupPoint: widget.passengerPickup,
                    dropoffPoint: widget.passengerDropoff,
                  ),
                ),
              );
            },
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
                      Text(
                        widget.passengerName,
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
                          Text(
                            widget.passengerRating,
                            style: const TextStyle(
                              color: Color(0xFF070C13),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w400,
                              decoration: TextDecoration.underline,
                              height: 1.33,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.person_rounded,
                            size: 16,
                            color: Color(0xFF95969C),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.requestedSeats} ${_pluralSeats(widget.requestedSeats)}',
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
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: widget.passengerPhone));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Номер телефона скопирован'),
                  duration: Duration(seconds: 2),
                  backgroundColor: Color(0xFF1EB74D),
                ),
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFE4E5E6),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Номер телефона',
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
                    widget.passengerPhone,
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
    );
  }

  Widget _buildPointRow({
    required Widget indicator,
    required String label,
    required double fontSize,
  }) {
    return Row(
      children: [
        SizedBox(width: 10, height: 10, child: indicator),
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
          ),
        ),
      ],
    );
  }

  Widget _buildDashedConnector() {
    return SizedBox(
      width: 10,
      height: 18,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          3,
          (_) => Container(
            width: 1.5,
            height: 3,
            color: const Color(0xFFCACBCE),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBox({required String title, required String value}) {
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

  String _pluralStops(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'остановка';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'остановки';
    }
    return 'остановок';
  }

  String _pluralSeats(int count) {
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) return 'место';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'места';
    }
    return 'мест';
  }
}
