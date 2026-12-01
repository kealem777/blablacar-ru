import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';

/// Screen: "Изменение стоимости" (Price Editing for Trip / Stops / Boarding)
class DriverEditTripPriceScreen extends StatefulWidget {
  final TripCreationDraft draft;

  const DriverEditTripPriceScreen({
    super.key,
    required this.draft,
  });

  @override
  State<DriverEditTripPriceScreen> createState() =>
      _DriverEditTripPriceScreenState();
}

class _DriverEditTripPriceScreenState extends State<DriverEditTripPriceScreen> {
  late TextEditingController _basePriceController;
  late TextEditingController _boardingMinController;

  final Map<String, TextEditingController> _segmentControllers = {};
  final Map<String, FocusNode> _segmentFocusNodes = {};
  final FocusNode _boardingFocusNode = FocusNode();
  final FocusNode _basePriceFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final d = widget.draft;

    _basePriceController = TextEditingController(
      text: d.basePrice > 0 ? d.basePrice.toStringAsFixed(0) : '1200',
    );

    _boardingMinController = TextEditingController(
      text: d.boardingMinPrice > 0 ? d.boardingMinPrice.toStringAsFixed(0) : '300',
    );

    // Build segments between consecutive points
    final points = d.allRoutePoints;
    if (points.length >= 2) {
      for (int i = 0; i < points.length - 1; i++) {
        final from = points[i];
        final to = points[i + 1];
        final key = '$from -> $to';
        final existing = d.stopPrices[key];
        _segmentControllers[key] = TextEditingController(
          text: existing != null && existing > 0
              ? existing.toStringAsFixed(0)
              : '600',
        );
        _segmentFocusNodes[key] = FocusNode();
      }
    }
  }

  @override
  void dispose() {
    _basePriceController.dispose();
    _boardingMinController.dispose();
    _basePriceFocusNode.dispose();
    _boardingFocusNode.dispose();
    for (final c in _segmentControllers.values) {
      c.dispose();
    }
    for (final f in _segmentFocusNodes.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _savePrices() {
    final base = double.tryParse(_basePriceController.text.trim()) ??
        widget.draft.basePrice;
    final boarding = double.tryParse(_boardingMinController.text.trim()) ??
        widget.draft.boardingMinPrice;

    widget.draft.basePrice = base;
    widget.draft.boardingMinPrice = boarding;

    for (final entry in _segmentControllers.entries) {
      final val = double.tryParse(entry.value.text.trim());
      if (val != null) {
        widget.draft.stopPrices[entry.key] = val;
      }
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.draft.allRoutePoints;
    final hasIntermediate = widget.draft.intermediateStops.isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Header with circular back button and centered title
              _buildHeader(),

              // Scrollable price sections
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 12,
                    bottom: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card 1: Stops pricing ("Между остановками" / "Весь маршрут")
                      if (hasIntermediate && points.length >= 2) ...[
                        _buildBetweenStopsCard(points),
                        const SizedBox(height: 16),
                      ] else ...[
                        _buildWholeRouteCard(),
                        const SizedBox(height: 16),
                      ],

                      // Card 2: Boarding minimum price ("Стоимость посадки")
                      _buildBoardingPriceCard(),
                    ],
                  ),
                ),
              ),

              // Bottom Button: "Далее"
              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  // MARK: - Header
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Circular Back Button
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

          // Centered Title
          const Expanded(
            child: Text(
              'Изменение стоимости',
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

          // Trailing placeholder to keep title centered
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // MARK: - Between Stops Card
  Widget _buildBetweenStopsCard(List<String> points) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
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

          // Consecutive segments
          for (int i = 0; i < points.length - 1; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _buildSegmentPriceRow(
              from: points[i],
              to: points[i + 1],
              controller: _segmentControllers['${points[i]} -> ${points[i + 1]}']!,
              focusNode: _segmentFocusNodes['${points[i]} -> ${points[i + 1]}']!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSegmentPriceRow({
    required String from,
    required String to,
    required TextEditingController controller,
    required FocusNode focusNode,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Route segment label: From -> To
        Row(
          children: [
            Expanded(
              child: Text(
                '$from  →  $to',
                style: const TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.38,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Input Box (52px height)
        Container(
          width: double.infinity,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: focusNode.hasFocus
                  ? const Color(0xFF0C0C0C)
                  : const Color(0xFFE4E5E6),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const Text(
                '₽',
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.38,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // MARK: - Whole Route Card
  Widget _buildWholeRouteCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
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
          Text(
            '${widget.draft.departurePoint}  →  ${widget.draft.destinationPoint}',
            style: const TextStyle(
              color: Color(0x7F0C0C0C),
              fontSize: 13,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w400,
              height: 1.38,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: _basePriceFocusNode.hasFocus
                    ? const Color(0xFF0C0C0C)
                    : const Color(0xFFE4E5E6),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _basePriceController,
                    focusNode: _basePriceFocusNode,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const Text(
                  '₽',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Boarding Minimum Price Card ("Стоимость посадки")
  Widget _buildBoardingPriceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E5E6), width: 1),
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
          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: _boardingFocusNode.hasFocus
                    ? const Color(0xFF0C0C0C)
                    : const Color(0xFFE4E5E6),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Цена',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 12,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.2,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _boardingMinController,
                          focusNode: _boardingFocusNode,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  '₽',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // MARK: - Bottom Button
  Widget _buildBottomButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        border: Border(
          top: BorderSide(color: Color(0xFFE4E5E6), width: 1),
        ),
      ),
      child: InkWell(
        onTap: _savePrices,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1EB74D),
            borderRadius: BorderRadius.circular(12),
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
    );
  }
}
