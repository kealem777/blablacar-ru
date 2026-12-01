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
                          fontWeight: FontWeight.w700,
                          height: 1.20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance spacing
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
                      // Step Indicator: "Шаг 1 из 6" aligned right
                      Align(
                        alignment: Alignment.centerRight,
                        child: const Text(
                          'Шаг 1 из 6',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.33,
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Section Title: "Тип заказа"
                      const Text(
                        'Тип заказа',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 1. Car Option Card
                      InkWell(
                        onTap: () {
                          setState(() {
                            _draft.vehicleType = TripVehicleType.car;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 108),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isCarSelected
                                  ? const Color(0xFF1EB74D)
                                  : Colors.transparent,
                              width: 1.0,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Text & Radio
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Radio indicator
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
                                    child: isCarSelected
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        Text(
                                          'Автомобиль',
                                          style: TextStyle(
                                            color: Color(0xFF0C0C0C),
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            height: 1.29,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Легковой автомобиль (до 4 мест)',
                                          style: TextStyle(
                                            color: Color(0x7F0C0C0C),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                            height: 1.33,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 100), // Space for image
                                ],
                              ),
                              // Car illustration
                              Positioned(
                                right: 0,
                                top: 0,
                                bottom: 0,
                                child: Image.asset(
                                  'assets/images/car_largus_green.png',
                                  fit: BoxFit.contain,
                                  width: 110,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 2. Bus Option Card
                      InkWell(
                        onTap: () {
                          setState(() {
                            _draft.vehicleType = TripVehicleType.bus;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 108),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isBusSelected
                                  ? const Color(0xFF1EB74D)
                                  : Colors.transparent,
                              width: 1.0,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Text & Radio
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Radio indicator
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
                                    child: isBusSelected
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: const [
                                        Text(
                                          'Автобус',
                                          style: TextStyle(
                                            color: Color(0xFF0C0C0C),
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            height: 1.29,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Микроавтобус или автобус (от 5 мест)',
                                          style: TextStyle(
                                            color: Color(0x7F0C0C0C),
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                            height: 1.33,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 100), // Space for image
                                ],
                              ),
                              // Bus illustration
                              Positioned(
                                right: 0,
                                top: 0,
                                bottom: 0,
                                child: Image.asset(
                                  'assets/images/bus_gazelle_green.png',
                                  fit: BoxFit.contain,
                                  width: 110,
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

              // Bottom Sticky Button "Далее" matching Figma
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
}
