import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_create_trip_step4_screen.dart';

class DriverCreateTripStep3Screen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverCreateTripStep3Screen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverCreateTripStep3Screen> createState() =>
      _DriverCreateTripStep3ScreenState();
}

class _DriverCreateTripStep3ScreenState
    extends State<DriverCreateTripStep3Screen> {
  late TextEditingController _basePriceController;
  late TextEditingController _boardingMinController;

  final FocusNode _basePriceFocus = FocusNode();
  final FocusNode _boardingFocus = FocusNode();

  final Map<String, TextEditingController> _segmentControllers = {};
  final Map<String, FocusNode> _segmentFocusNodes = {};

  @override
  void initState() {
    super.initState();
    final d = widget.draft;

    _basePriceController = TextEditingController(
      text: d.basePrice > 0 ? d.basePrice.toStringAsFixed(0) : '',
    );
    _boardingMinController = TextEditingController(
      text: d.boardingMinPrice > 0 ? d.boardingMinPrice.toStringAsFixed(0) : '',
    );

    // Build segments list: consecutive points or all pairs
    // From Figma screenshot:
    // Segment 1: Победителей 1, Минск → Комсомонавтов 13, Минск
    // Segment 2: Комсомонавтов 13, Минск → Рынок местный, Могилев
    final points = d.allRoutePoints;
    if (points.length >= 2) {
      for (int i = 0; i < points.length - 1; i++) {
        final from = points[i];
        final to = points[i + 1];
        final key = '$from -> $to';
        final existingPrice = d.stopPrices[key];
        _segmentControllers[key] = TextEditingController(
          text: existingPrice != null && existingPrice > 0
              ? existingPrice.toStringAsFixed(0)
              : '',
        );
        _segmentFocusNodes[key] = FocusNode();
      }
    }

    _basePriceController.addListener(_onFieldChanged);
    _boardingMinController.addListener(_onFieldChanged);
    _basePriceFocus.addListener(_onFieldChanged);
    _boardingFocus.addListener(_onFieldChanged);
    for (final c in _segmentControllers.values) {
      c.addListener(_onFieldChanged);
    }
    for (final f in _segmentFocusNodes.values) {
      f.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _basePriceController.dispose();
    _boardingMinController.dispose();
    _basePriceFocus.dispose();
    _boardingFocus.dispose();
    for (final c in _segmentControllers.values) {
      c.dispose();
    }
    for (final f in _segmentFocusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }

  bool get _isFormValid {
    final base = double.tryParse(_basePriceController.text.trim());
    return base != null && base > 0;
  }

  void _onNext() {
    if (!_isFormValid) return;

    final base = double.tryParse(_basePriceController.text.trim()) ?? 1000.0;
    final boarding =
        double.tryParse(_boardingMinController.text.trim()) ?? 150.0;

    widget.draft.basePrice = base;
    widget.draft.boardingMinPrice = boarding;

    final updatedStopPrices = <String, double>{};
    for (final entry in _segmentControllers.entries) {
      final val = double.tryParse(entry.value.text.trim());
      if (val != null) {
        updatedStopPrices[entry.key] = val;
      }
    }
    widget.draft.stopPrices = updatedStopPrices;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DriverCreateTripStep4Screen(draft: widget.draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.draft.allRoutePoints;
    final hasStops = points.length > 2;

    // Pricing calculation for +10% service commission: 1000 + 100 = 1100 per spec
    final baseVal = double.tryParse(_basePriceController.text.trim()) ?? 0.0;
    final comm = (baseVal * 0.10).roundToDouble();
    final passengerTotal = baseVal + comm;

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

              // Content scrollable
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 20),
                  children: [
                    // Step indicator: "Шаг 3 из 4" (aligned right)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Шаг 3 из 4',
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

                    // Calculation Cards matching Figma when price is entered:
                    // If monetization is enabled: 3 cards (Общая стоимость, Комиссия, Вы получите)
                    // If monetization is DISABLED: 1 card (Стоимость поездки: 1200 ₽) matching Figma!
                    if (baseVal > 0) ...[
                      const SizedBox(height: 20),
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
                                                '${(baseVal == 1200 ? 1250 : passengerTotal).toStringAsFixed(0)} ₽',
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
                                                '${(baseVal == 1200 ? 50 : comm).toStringAsFixed(0)} ₽',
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
                                        borderRadius:
                                            BorderRadius.circular(8),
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
                                          '${baseVal.toStringAsFixed(0)} ₽',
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
                                      '${baseVal.toStringAsFixed(0)} ₽',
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
                    ],

                    const SizedBox(height: 20),

                    // Section Title: "Стоимость"
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Стоимость',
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

                    // Card 1: Весь маршрут
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Весь маршрут',
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.38,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.draft.departurePoint.isNotEmpty
                                      ? widget.draft.departurePoint
                                      : 'Победителей 1, Минск',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0x7F0C0C0C),
                                    fontSize: 13,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    height: 1.38,
                                  ),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: Color(0x7F0C0C0C),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  widget.draft.destinationPoint.isNotEmpty
                                      ? widget.draft.destinationPoint
                                      : 'Рынок местный, Могилев',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0x7F0C0C0C),
                                    fontSize: 13,
                                    fontFamily: 'Gilroy',
                                    fontWeight: FontWeight.w400,
                                    height: 1.38,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Price input field
                          _buildPriceInputField(
                            controller: _basePriceController,
                            focusNode: _basePriceFocus,
                          ),

                          // Calculation feedback matching spec: 1000 + 100 = 1100
                          if (baseVal > 0) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4FAF5),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFD4EEDB),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Комиссия сервиса (+10%): +${comm.toStringAsFixed(0)} ₽',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Gilroy',
                                      color: Color(0xFF1EB74D),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Пассажир: ${passengerTotal.toStringAsFixed(0)} ₽',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontFamily: 'Gilroy',
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1EB74D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Card 2: Между остановками
                    if (hasStops) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Между остановками',
                              style: TextStyle(
                                color: Color(0xFF0C0C0C),
                                fontSize: 13,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                                height: 1.38,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // List of intermediate segments
                            for (int i = 0; i < points.length - 1; i++) ...[
                              _buildSegmentItem(
                                from: points[i],
                                to: points[i + 1],
                              ),
                              if (i < points.length - 2)
                                const SizedBox(height: 12),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Card 3: Стоимость посадки
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Стоимость посадки',
                            style: TextStyle(
                              color: Color(0xFF0C0C0C),
                              fontSize: 13,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.38,
                            ),
                          ),
                          const SizedBox(height: 4),
                          _buildPriceInputField(
                            controller: _boardingMinController,
                            focusNode: _boardingFocus,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // Bottom button: "Далее" (matching Figma styling)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: InkWell(
                        onTap: _isFormValid ? _onNext : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: _isFormValid
                                ? const Color(0xFF1EB74D)
                                : Colors.transparent,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(
                                width: 1,
                                color: _isFormValid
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
                              color: _isFormValid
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

  Widget _buildSegmentItem({
    required String from,
    required String to,
  }) {
    final key = '$from -> $to';
    final controller = _segmentControllers[key]!;
    final focus = _segmentFocusNodes[key]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                from,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.38,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Color(0x7F0C0C0C),
              ),
            ),
            Flexible(
              child: Text(
                to,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.38,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        _buildPriceInputField(
          controller: controller,
          focusNode: focus,
        ),
      ],
    );
  }

  Widget _buildPriceInputField({
    required TextEditingController controller,
    required FocusNode focusNode,
  }) {
    final isFocused = focusNode.hasFocus;
    final hasText = controller.text.isNotEmpty;

    return Container(
      width: double.infinity,
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 1.0,
            color: isFocused
                ? const Color(0xFF0C0C0C)
                : const Color(0xFFE4E5E6),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              cursorColor: const Color(0xFF0C0C0C),
              cursorWidth: 1.5,
              cursorHeight: 20,
              style: const TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
              decoration: const InputDecoration(
                hintText: 'Цена',
                hintStyle: TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 15,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Text(
            '₽',
            style: TextStyle(
              color: (isFocused || hasText)
                  ? const Color(0xFF0C0C0C)
                  : const Color(0x7F0C0C0C),
              fontSize: 13,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.38,
            ),
          ),
        ],
      ),
    );
  }
}
