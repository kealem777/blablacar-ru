import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step2_screen.dart';

class DriverCreateTripStep1Screen extends StatefulWidget {
  final TripCreationDraft? initialDraft;

  const DriverCreateTripStep1Screen({
    super.key,
    this.initialDraft,
  });

  @override
  State<DriverCreateTripStep1Screen> createState() =>
      _DriverCreateTripStep1ScreenState();
}

class _DriverCreateTripStep1ScreenState
    extends State<DriverCreateTripStep1Screen> {
  late TripCreationDraft _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft ?? TripCreationDraft();
  }

  void _onNext() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DriverCreateTripStep2Screen(draft: _draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCarSelected = _draft.vehicleType == TripVehicleType.car;
    final isBusSelected = _draft.vehicleType == TripVehicleType.bus;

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

              // Content Body
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 1 из 6',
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
                      const Text(
                        'Тип заказа',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 1. Car Option Card (clean Row — zero text/image overlap)
                      _buildVehicleOptionCard(
                        title: 'Автомобиль',
                        subtitle: 'Легковой автомобиль',
                        assetPath: 'assets/images/car_largus_green.png',
                        isSelected: isCarSelected,
                        onTap: () {
                          setState(() {
                            _draft.vehicleType = TripVehicleType.car;
                          });
                        },
                      ),

                      const SizedBox(height: 12),

                      // 2. Bus Option Card
                      _buildVehicleOptionCard(
                        title: 'Автобус',
                        subtitle: 'Пассажирский автобус',
                        assetPath: 'assets/images/bus_gazelle_green.png',
                        isSelected: isBusSelected,
                        onTap: () {
                          setState(() {
                            _draft.vehicleType = TripVehicleType.bus;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Sticky Button "Далее"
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
                      backgroundColor: const Color(0xFF1EB74D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _onNext,
                    child: const Text(
                      'Далее',
                      style: TextStyle(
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
      ),
    );
  }

  Widget _buildVehicleOptionCard({
    required String title,
    required String subtitle,
    required String assetPath,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 108),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? const Color(0xFF1EB74D) : const Color(0xFFE4E5E6),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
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
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1EB74D),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 17,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                      height: 1.29,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0x7F0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 104,
              height: 76,
              child: Image.asset(
                assetPath,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
