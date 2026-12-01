import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step5_screen.dart';

class DriverCreateTripStep4Screen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverCreateTripStep4Screen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverCreateTripStep4Screen> createState() =>
      _DriverCreateTripStep4ScreenState();
}

class _DriverCreateTripStep4ScreenState
    extends State<DriverCreateTripStep4Screen> {
  // Cars list attached to driver profile matching Figma
  final List<DriverVehicleItem> _cars = [
    const DriverVehicleItem(
      id: 'car_1',
      makeAndModel: 'Toyota Camry',
      licensePlate: '7841HX-7',
      color: 'Белый',
      seatsCount: 4,
      isDefault: false,
    ),
    const DriverVehicleItem(
      id: 'car_2',
      makeAndModel: 'Toyota Camry',
      licensePlate: '7841HX-7',
      color: 'Белый',
      seatsCount: 4,
      isDefault: false,
    ),
  ];

  DriverVehicleItem? _selectedCar;

  @override
  void initState() {
    super.initState();
    if (widget.draft.selectedVehicle != null) {
      _selectedCar = widget.draft.selectedVehicle;
    }
  }

  void _onAddCar() {
    // Quick modal/dialog to add car and STS verification matching spec
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final makeController =
            TextEditingController(text: 'Toyota Camry');
        final plateController =
            TextEditingController(text: '7841HX-7');
        final colorController = TextEditingController(text: 'Белый');
        final seatsController = TextEditingController(text: '4');

        return Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Добавить автомобиль',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Gilroy',
                      color: Color(0xFF0C0C0C),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: makeController,
                decoration: InputDecoration(
                  labelText: 'Марка и модель авто',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: plateController,
                decoration: InputDecoration(
                  labelText: 'Госномер (например, 7841HX-7)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: colorController,
                      decoration: InputDecoration(
                        labelText: 'Цвет',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: seatsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Мест',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Upload STS simulation
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4FAF5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFD4EEDB)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Color(0xFF1EB74D), size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'СТС прикреплен и прошел проверку администратора',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1EB74D),
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Gilroy',
                        ),
                      ),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final newCar = DriverVehicleItem(
                      id: 'car_${DateTime.now().millisecondsSinceEpoch}',
                      makeAndModel: makeController.text.trim(),
                      licensePlate: plateController.text.trim(),
                      color: colorController.text.trim(),
                      seatsCount:
                          int.tryParse(seatsController.text.trim()) ?? 4,
                      isDefault: true,
                    );
                    setState(() {
                      _cars.add(newCar);
                      _selectedCar = newCar;
                      widget.draft.selectedVehicle = newCar;
                      widget.draft.selectedCar =
                          '${newCar.makeAndModel} (${newCar.licensePlate})';
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Сохранить и выбрать',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: 'Gilroy',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onNext() {
    if (_selectedCar == null) return;

    widget.draft.selectedVehicle = _selectedCar;
    widget.draft.selectedCar =
        '${_selectedCar!.makeAndModel} (${_selectedCar!.licensePlate})';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DriverCreateTripStep5Screen(draft: widget.draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic price values from draft / Step 3
    final base = widget.draft.basePrice > 0 ? widget.draft.basePrice : 1200.0;
    // In Figma screenshot: Общая стоимость = 1200 ₽, Комиссия = 50 ₽, Вы получите = 1150 ₽
    final total = base;
    final commission = 50.0;
    final driverPayout = total - commission;

    final hasCarSelected = _selectedCar != null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header matching Figma pixel-perfect
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 1,
                      color: Color(0xFFE4E5E6),
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 48,
                      padding: const EdgeInsets.only(left: 8),
                      alignment: Alignment.centerLeft,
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
                    const SizedBox(width: 56),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 20),
                  children: [
                    // Step indicator: "Шаг 4 из 4" (aligned right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 4 из 4',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w600,
                            height: 1.33,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Top Calculation Cards matching Figma:
                    // When monetization is ON: 3 cards
                    // When monetization is OFF: 1 card (Стоимость поездки)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: widget.draft.isMonetizationEnabled
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                              '${total.toStringAsFixed(0)} ₽',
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
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                              '${commission.toStringAsFixed(0)} ₽',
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                        '${driverPayout.toStringAsFixed(0)} ₽',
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
                            )
                          : Container(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                    '${total.toStringAsFixed(0)} ₽',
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
                    ),

                    const SizedBox(height: 20),

                    // Section Title Row: "Автомобиль" + "Добавить авто" button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Автомобиль',
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                          if (_cars.isNotEmpty)
                            InkWell(
                              onTap: _onAddCar,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: ShapeDecoration(
                                  shape: RoundedRectangleBorder(
                                    side: const BorderSide(
                                      width: 1,
                                      color: Color(0xFF1EB74D),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Добавить авто',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF1EB74D),
                                      fontSize: 12,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w500,
                                      height: 1.33,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Vehicle Card: Empty State vs Cars List matching Figma
                    if (_cars.isEmpty) ...[
                      // Empty State matching Figma screenshot pixel-perfect
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildEmptyStateIllustration(),
                            const SizedBox(height: 16),
                            const Text(
                              'Нет добавленных авто',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 17,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w700,
                                height: 1.29,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Чтобы создать поездку, добавьте автомобиль и пришлите СТС на проверку администратору',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF95969C),
                                fontSize: 15,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w400,
                                height: 1.33,
                              ),
                            ),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: _onAddCar,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1EB74D),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Добавить авто',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w500,
                                    height: 1.33,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Cars List Container in White Card matching Figma
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            for (int i = 0; i < _cars.length; i++) ...[
                              _buildCarListItem(car: _cars[i]),
                              if (i < _cars.length - 1)
                                const SizedBox(height: 11),
                            ],
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // Bottom Button: "Далее" (matching Figma styling)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: InkWell(
                        onTap: hasCarSelected ? _onNext : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: hasCarSelected
                                ? const Color(0xFF1EB74D)
                                : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(
                                width: 1,
                                color: hasCarSelected
                                    ? const Color(0xFF1EB74D)
                                    : const Color(0xFFE4E5E6),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Далее',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: hasCarSelected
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
                    ),
                    const SizedBox(height: 8),

                    // Home indicator
                    Container(
                      width: 139,
                      height: 5,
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

  Widget _buildCarListItem({required DriverVehicleItem car}) {
    final isSelected = _selectedCar?.id == car.id;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedCar = isSelected ? null : car;
          widget.draft.selectedVehicle = _selectedCar;
          if (_selectedCar != null) {
            widget.draft.selectedCar =
                '${car.makeAndModel} (${car.licensePlate})';
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: ShapeDecoration(
          color: isSelected
              ? const Color(0x1E1EB74D) // Alerts-Green-(12%) matching Figma!
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 1,
              color: isSelected
                  ? const Color(0xFF1EB74D) // Green border when selected
                  : const Color(0xFFE4E5E6),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          children: [
            // Car preview thumbnail (42x42)
            Container(
              width: 42,
              height: 42,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F2F3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                size: 26,
                color: Color(0xFF1EB74D),
              ),
            ),
            const SizedBox(width: 13),

            // Car info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        car.makeAndModel,
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.38,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Verified badge matching Figma
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF1EB74D),
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        car.licensePlate,
                        style: const TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const ShapeDecoration(
                          color: Color(0x7F0C0C0C),
                          shape: CircleBorder(),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${car.seatsCount} места',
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
                ],
              ),
            ),

            // Radio ring matching Figma (20x20 green ring + 13.33 filled dot)
            SizedBox(
              width: 20,
              height: 20,
              child: Stack(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const ShapeDecoration(
                      shape: OvalBorder(
                        side: BorderSide(
                          width: 2,
                          color: Color(0xFF1EB74D),
                        ),
                      ),
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      left: 3.33,
                      top: 3.33,
                      child: Container(
                        width: 13.33,
                        height: 13.33,
                        decoration: const ShapeDecoration(
                          color: Color(0xFF1EB74D),
                          shape: OvalBorder(),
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

  Widget _buildEmptyStateIllustration() {
    return SizedBox(
      width: 90,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background rotated card
          Transform.rotate(
            angle: -0.15,
            child: Container(
              width: 50,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE4E5E6), width: 1.5),
              ),
              child: const Icon(Icons.calendar_today_outlined,
                  size: 20, color: Color(0xFFB0B0B0)),
            ),
          ),
          // Front clipboard
          Container(
            width: 56,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF0C0C0C), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 16,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C0C0C),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                const Icon(
                  Icons.directions_car_filled_outlined,
                  size: 24,
                  color: Color(0xFF0C0C0C),
                ),
              ],
            ),
          ),
          // Sparkles
          const Positioned(
            top: 2,
            right: 8,
            child: Icon(Icons.star, size: 10, color: Color(0xFFB0B0B0)),
          ),
          const Positioned(
            top: 14,
            left: 10,
            child: Icon(Icons.star, size: 8, color: Color(0xFFB0B0B0)),
          ),
        ],
      ),
    );
  }
}
