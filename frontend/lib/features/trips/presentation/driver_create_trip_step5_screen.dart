import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step6_screen.dart';

class DriverCreateTripStep5Screen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverCreateTripStep5Screen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverCreateTripStep5Screen> createState() =>
      _DriverCreateTripStep5ScreenState();
}

class _DriverCreateTripStep5ScreenState
    extends State<DriverCreateTripStep5Screen> {
  late bool _hasChildSeat;
  late bool _allowsLuggage;
  late bool _allowsPets;
  late bool _allowsParcel;
  late Set<ParcelSize> _selectedParcelSizes;
  late bool _parcelOnlyWithoutPassenger;

  @override
  void initState() {
    super.initState();
    final d = widget.draft;
    _hasChildSeat = d.hasChildSeat;
    _allowsLuggage = d.allowsLuggage;
    _allowsPets = d.allowsPets;
    _allowsParcel = d.allowsParcel;
    _selectedParcelSizes = Set<ParcelSize>.from(d.selectedParcelSizes);
    _parcelOnlyWithoutPassenger = d.parcelOnlyWithoutPassenger;
  }

  int _calcMaxParcelPrice() {
    if (_selectedParcelSizes.contains(ParcelSize.l)) return 350;
    if (_selectedParcelSizes.contains(ParcelSize.m)) return 250;
    if (_selectedParcelSizes.contains(ParcelSize.s)) return 150;
    return 150;
  }

  String _formatParcelPriceLabel() {
    if (!_allowsParcel || _selectedParcelSizes.isEmpty) {
      return 'Отключено';
    }
    if (_selectedParcelSizes.length == 1) {
      if (_selectedParcelSizes.contains(ParcelSize.s)) return '150₽';
      if (_selectedParcelSizes.contains(ParcelSize.m)) return '250₽';
      if (_selectedParcelSizes.contains(ParcelSize.l)) return '350₽';
    }
    return 'до ${_calcMaxParcelPrice()}₽';
  }

  void _onNext() {
    widget.draft.hasChildSeat = _hasChildSeat;
    widget.draft.allowsLuggage = _allowsLuggage;
    widget.draft.allowsPets = _allowsPets;
    widget.draft.allowsParcel = _allowsParcel;
    widget.draft.selectedParcelSizes = Set<ParcelSize>.from(_selectedParcelSizes);
    widget.draft.parcelPrice = _calcMaxParcelPrice().toDouble();
    widget.draft.parcelOnlyWithoutPassenger = _parcelOnlyWithoutPassenger;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DriverCreateTripStep6Screen(draft: widget.draft),
      ),
    );
  }

  void _openParcelSettings() {
    // Temporary state during modal editing
    final tempSizes = Set<ParcelSize>.from(_selectedParcelSizes);
    bool tempWithoutPassenger = _parcelOnlyWithoutPassenger;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final hasSelection = tempSizes.isNotEmpty;

            return Container(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar: 43x5, #CACBCE
                    Center(
                      child: Container(
                        width: 43,
                        height: 5,
                        margin: const EdgeInsets.only(top: 4, bottom: 16),
                        decoration: ShapeDecoration(
                          color: const Color(0xFFCACBCE),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                    ),

                    // Header: "Посылка"
                    const Text(
                      'Посылка',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Gilroy',
                        color: Color(0xFF0C0C0C),
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Subtitle: "Укажите размер вашей посылки"
                    const Text(
                      'Укажите размер вашей посылки',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Gilroy',
                        color: Color(0x7F0C0C0C),
                        height: 1.33,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Card 1: Маленькая
                    _buildParcelSizeCard(
                      size: ParcelSize.s,
                      title: 'Маленькая',
                      subtitle: 'Конверты, ключи...',
                      priceText: '+150₽',
                      isSelected: tempSizes.contains(ParcelSize.s),
                      onToggle: () {
                        setModalState(() {
                          if (tempSizes.contains(ParcelSize.s)) {
                            tempSizes.remove(ParcelSize.s);
                          } else {
                            tempSizes.add(ParcelSize.s);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 8),

                    // Card 2: Средняя
                    _buildParcelSizeCard(
                      size: ParcelSize.m,
                      title: 'Средняя',
                      subtitle: 'до 50/40/30 до 10 кг',
                      priceText: '+250₽',
                      isSelected: tempSizes.contains(ParcelSize.m),
                      onToggle: () {
                        setModalState(() {
                          if (tempSizes.contains(ParcelSize.m)) {
                            tempSizes.remove(ParcelSize.m);
                          } else {
                            tempSizes.add(ParcelSize.m);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 8),

                    // Card 3: Большая
                    _buildParcelSizeCard(
                      size: ParcelSize.l,
                      title: 'Большая',
                      subtitle: 'до 80/60/50 до 30 кг',
                      priceText: '+350₽',
                      isSelected: tempSizes.contains(ParcelSize.l),
                      onToggle: () {
                        setModalState(() {
                          if (tempSizes.contains(ParcelSize.l)) {
                            tempSizes.remove(ParcelSize.l);
                          } else {
                            tempSizes.add(ParcelSize.l);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Option: Без проезда пассажира
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.person_off_outlined,
                            size: 20,
                            color: Color(0x7F0C0C0C),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Без проезда пассажира',
                                  style: TextStyle(
                                    color: Color(0xFF0C0C0C),
                                    fontSize: 13,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w600,
                                    height: 1.38,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Можно отправить только посылку, без места в авто',
                                  style: TextStyle(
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
                          const SizedBox(width: 8),
                          // Custom Switch
                          _buildSwitchWidget(
                            value: tempWithoutPassenger,
                            onTap: () {
                              setModalState(() {
                                tempWithoutPassenger = !tempWithoutPassenger;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Action buttons: Отмена & Добавить
                    Row(
                      children: [
                        // Button: Отмена
                        Expanded(
                          child: InkWell(
                            onTap: () => Navigator.pop(ctx),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  side: const BorderSide(
                                    width: 1,
                                    color: Color(0xFF1EB74D),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Отмена',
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

                        // Button: Добавить
                        Expanded(
                          child: InkWell(
                            onTap: hasSelection
                                ? () {
                                    setState(() {
                                      _selectedParcelSizes = tempSizes;
                                      _allowsParcel = true;
                                      _parcelOnlyWithoutPassenger =
                                          tempWithoutPassenger;
                                    });
                                    Navigator.pop(ctx);
                                  }
                                : null,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: hasSelection
                                    ? const Color(0xFF1EB74D)
                                    : const Color(0xFFF1F2F3),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 1,
                                    color: hasSelection
                                        ? const Color(0xFF1EB74D)
                                        : const Color(0xFFE4E5E6),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Добавить',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: hasSelection
                                      ? Colors.white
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
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildParcelSizeCard({
    required ParcelSize size,
    required String title,
    required String subtitle,
    required String priceText,
    required bool isSelected,
    required VoidCallback onToggle,
  }) {
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: ShapeDecoration(
          color: isSelected
              ? const Color(0x1E1EB74D) /* Alerts-Green-(12%) */
              : Colors.white,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 1,
              color: isSelected
                  ? const Color(0xFF1EB74D)
                  : const Color(0xFFE4E5E6),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Trunk illustration: 42x42, radius 8
            _buildTrunkIllustration(size),
            const SizedBox(width: 8),

            // Title & subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF070C13),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                      height: 1.33,
                    ),
                  ),
                  const SizedBox(height: 2),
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

            // Price
            Text(
              priceText,
              style: const TextStyle(
                color: Color(0xFF1EB74D),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(width: 8),

            // Figma square checkbox: 18x18, border 2px #1EB74D, radius 4
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: isSelected ? const Color(0xFF1EB74D) : Colors.white,
                shape: RoundedRectangleBorder(
                  side: isSelected
                      ? BorderSide.none
                      : const BorderSide(
                          width: 2,
                          color: Color(0xFF1EB74D),
                        ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // Trunk illustration representing open car rear hatchback with box
  Widget _buildTrunkIllustration(ParcelSize size) {
    double boxWidth = 14;
    double boxHeight = 12;
    if (size == ParcelSize.m) {
      boxWidth = 18;
      boxHeight = 16;
    } else if (size == ParcelSize.l) {
      boxWidth = 24;
      boxHeight = 20;
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rear car body outline
          Positioned(
            top: 6,
            child: Container(
              width: 32,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFF2C3E50),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          // Open hatch inner cavity
          Positioned(
            top: 10,
            child: Container(
              width: 26,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          // Tail lights
          Positioned(
            left: 7,
            top: 22,
            child: Container(
              width: 4,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          Positioned(
            right: 7,
            top: 22,
            child: Container(
              width: 4,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
          // Brown parcel box inside trunk
          Positioned(
            bottom: 11,
            child: Container(
              width: boxWidth,
              height: boxHeight,
              decoration: BoxDecoration(
                color: const Color(0xFFD2A679),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(
                  color: const Color(0xFF8B5A2B),
                  width: 0.8,
                ),
              ),
              child: Center(
                child: Container(
                  width: 3,
                  height: boxHeight,
                  color: const Color(0xFFC49A6C),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchWidget({
    required bool value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(75),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 39,
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1.50),
        decoration: ShapeDecoration(
          color: value ? const Color(0xFF1EB74D) : const Color(0xFFF1F2F3),
          shape: RoundedRectangleBorder(
            side: BorderSide(
              width: 1.50,
              color: value
                  ? const Color(0xFF1EB74D)
                  : const Color(0xFFE4E5E6),
            ),
            borderRadius: BorderRadius.circular(75),
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 150),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: ShapeDecoration(
              color: value ? Colors.white : const Color(0xFF95969C),
              shape: const CircleBorder(),
            ),
          ),
        ),
      ),
    );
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
                    // Step indicator: "Шаг 5 из 6" (aligned right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 5 из 6',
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

                    // Section Title: "Дополнительные услуги"
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Дополнительные услуги',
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

                    // White Card matching Figma pixel-perfect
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
                          // Item 1: Детское кресло
                          _buildSwitchServiceRow(
                            icon: Icons.child_friendly_rounded,
                            title: 'Детское кресло',
                            value: _hasChildSeat,
                            onChanged: (val) =>
                                setState(() => _hasChildSeat = val),
                          ),

                          // Item 2: Багаж
                          _buildSwitchServiceRow(
                            icon: Icons.shopping_bag_outlined,
                            title: 'Багаж',
                            value: _allowsLuggage,
                            onChanged: (val) =>
                                setState(() => _allowsLuggage = val),
                          ),

                          // Item 3: Животные
                          _buildSwitchServiceRow(
                            icon: Icons.pets_rounded,
                            title: 'Животные',
                            value: _allowsPets,
                            onChanged: (val) =>
                                setState(() => _allowsPets = val),
                          ),

                          // Item 4: Посылка (с ценником и стрелкой >)
                          InkWell(
                            onTap: _openParcelSettings,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.only(top: 8, bottom: 12),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(
                                        Icons.inventory_2_outlined,
                                        size: 18,
                                        color: Color(0x7F0C0C0C),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Посылка',
                                        style: TextStyle(
                                          color: Color(0xFF0C0C0C),
                                          fontSize: 13,
                                          fontFamily: 'Gilroy',
                                          fontWeight: FontWeight.w600,
                                          height: 1.38,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        _formatParcelPriceLabel(),
                                        style: TextStyle(
                                          color: _allowsParcel
                                              ? const Color(0xFF1EB74D)
                                              : const Color(0xFF95969C),
                                          fontSize: 15,
                                          fontFamily: 'Gilroy',
                                          fontWeight: FontWeight.w400,
                                          height: 1.33,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: Color(0xFF0C0C0C),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // Bottom Button: "Далее"
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: InkWell(
                        onTap: _onNext,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: 48,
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

  Widget _buildSwitchServiceRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 8, bottom: 12),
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
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: const Color(0x7F0C0C0C),
              ),
              const SizedBox(width: 8),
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
            ],
          ),
          _buildSwitchWidget(
            value: value,
            onTap: () => onChanged(!value),
          ),
        ],
      ),
    );
  }
}
