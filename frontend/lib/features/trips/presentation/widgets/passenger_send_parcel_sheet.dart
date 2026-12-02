import 'package:flutter/material.dart';
import '../passenger_trips_screen.dart';

class ParcelSizeOption {
  final String code; // 'S', 'M', 'L'
  final String title;
  final String description;
  final int price;

  const ParcelSizeOption({
    required this.code,
    required this.title,
    required this.description,
    required this.price,
  });

  static const List<ParcelSizeOption> all = [
    ParcelSizeOption(
      code: 'S',
      title: 'Маленькая',
      description: 'Конверты, ключи...',
      price: 150,
    ),
    ParcelSizeOption(
      code: 'M',
      title: 'Средняя',
      description: 'до 50/40/30 до 10 кг',
      price: 250,
    ),
    ParcelSizeOption(
      code: 'L',
      title: 'Большая',
      description: 'до 80/60/50 до 30 кг',
      price: 350,
    ),
  ];
}

class PassengerSendParcelResult {
  final ParcelSizeOption size;
  final String comment;
  final bool withoutPassenger;

  const PassengerSendParcelResult({
    required this.size,
    required this.comment,
    required this.withoutPassenger,
  });
}

/// BottomSheet: "Откликнуться на заказ" (Send Parcel / Отправить посылку)
Future<PassengerSendParcelResult?> showPassengerSendParcelSheet(
  BuildContext context, {
  required PassengerTripOffer trip,
}) {
  return showModalBottomSheet<PassengerSendParcelResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x660C0C0C),
    builder: (_) => _PassengerSendParcelSheet(trip: trip),
  );
}

class _PassengerSendParcelSheet extends StatefulWidget {
  final PassengerTripOffer trip;

  const _PassengerSendParcelSheet({required this.trip});

  @override
  State<_PassengerSendParcelSheet> createState() =>
      _PassengerSendParcelSheetState();
}

class _PassengerSendParcelSheetState extends State<_PassengerSendParcelSheet> {
  static const int _maxCommentLength = 250;

  bool _stopsExpanded = false;
  ParcelSizeOption? _selectedSize;
  bool _withoutPassenger = false;
  late final TextEditingController _commentController;

  List<ParcelSizeOption> get _availableSizes {
    if (widget.trip.parcelSizes.isEmpty) return ParcelSizeOption.all;
    final filtered = ParcelSizeOption.all
        .where((o) => widget.trip.parcelSizes.contains(o.code))
        .toList();
    return filtered.isEmpty ? ParcelSizeOption.all : filtered;
  }

  int get _maxPrice => _availableSizes
      .map((e) => e.price)
      .reduce((a, b) => a > b ? a : b);

  bool get _canSubmit => _selectedSize != null;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController()
      ..addListener(() => setState(() {}));
    // If no seats are left, default to parcel without passenger
    if (widget.trip.availableSeats <= 0) {
      _withoutPassenger = true;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickParcelSize() async {
    final chosen = await showModalBottomSheet<ParcelSizeOption>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x660C0C0C),
      builder: (sheetCtx) {
        ParcelSizeOption? tempSelected =
            _selectedSize ?? _availableSizes.firstOrNull;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final safeBottom = MediaQuery.of(ctx).padding.bottom;
            return Container(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + safeBottom),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F2F3),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 43,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCACBCE),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Посылка',
                    style: TextStyle(
                      color: Color(0xFF0C0C0C),
                      fontSize: 17,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w700,
                      height: 1.29,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Укажите размер вашей посылки',
                    style: TextStyle(
                      color: Color(0x7F0C0C0C),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w400,
                      height: 1.33,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._availableSizes.asMap().entries.map((entry) {
                    final opt = entry.value;
                    final isLast = entry.key == _availableSizes.length - 1;
                    final isSelected = tempSelected?.code == opt.code;
                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                      child: InkWell(
                        onTap: () => setModalState(() => tempSelected = opt),
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0x1E1EB74D)
                                : const Color(0xFFF6F7F8),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF1EB74D)
                                  : const Color(0xFFE4E5E6),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CustomPaint(
                                  painter: _TrunkParcelPainter(sizeCode: opt.code),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opt.title,
                                      style: const TextStyle(
                                        color: Color(0xFF0C0C0C),
                                        fontSize: 15,
                                        fontFamily: 'Gilroy',
                                        fontWeight: FontWeight.w500,
                                        height: 1.33,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      opt.description,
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
                              const SizedBox(width: 8),
                              Text(
                                '+${opt.price}₽',
                                style: const TextStyle(
                                  color: Color(0xFF1EB74D),
                                  fontSize: 15,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w500,
                                  height: 1.33,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFF1EB74D)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: const Color(0xFF1EB74D),
                                    width: 1.5,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF1EB74D),
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Отмена',
                              style: TextStyle(
                                color: Color(0xFF1EB74D),
                                fontSize: 13,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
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
                            onPressed: tempSelected != null
                                ? () => Navigator.of(ctx).pop(tempSelected)
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1EB74D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Добавить',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontFamily: 'Gilroy',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _selectedSize = chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final safeBottom = MediaQuery.of(context).padding.bottom;
    final trip = widget.trip;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xFFF1F2F3),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(bottom: 16 + safeBottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 43,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCACBCE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Отправка посылки',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 17,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                    height: 1.29,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Section: Маршрут
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Маршрут',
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
                      label: trip.startPoint,
                    ),
                    if (trip.stops.isNotEmpty) ...[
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
                                  color: Color(0xFF0C0C0C),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => setState(
                              () => _stopsExpanded = !_stopsExpanded,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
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
                                    '${trip.stops.length} ${_pluralStops(trip.stops.length)}',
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
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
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
                        ...trip.stops.map(
                          (s) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDashedConnector(height: 10),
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
                                label: s,
                                fontSize: 13,
                              ),
                            ],
                          ),
                        ),
                    ],
                    _buildDashedConnector(),
                    _buildPointRow(
                      indicator: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFF0C0C0C),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      label: trip.endPoint,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Section: Доп. услуги -> Посылка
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
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: _pickParcelSize,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_rounded,
                          size: 18,
                          color: Color(0xFF95969C),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedSize != null
                                    ? 'Посылка (${_selectedSize!.title})'
                                    : 'Посылка',
                                style: const TextStyle(
                                  color: Color(0xFF0C0C0C),
                                  fontSize: 13,
                                  fontFamily: 'Gilroy',
                                  fontWeight: FontWeight.w600,
                                  height: 1.38,
                                ),
                              ),
                              Text(
                                _selectedSize != null
                                    ? _selectedSize!.description
                                    : 'Груз различного веса',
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
                          _selectedSize != null
                              ? '${_selectedSize!.price}₽'
                              : 'до $_maxPrice₽',
                          style: const TextStyle(
                            color: Color(0xFF1EB74D),
                            fontSize: 15,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.33,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: Color(0xFF0C0C0C),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Comment Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _commentController,
                      maxLength: _maxCommentLength,
                      cursorColor: const Color(0xFF0C0C0C),
                      style: const TextStyle(
                        color: Color(0xFF0C0C0C),
                        fontSize: 15,
                        fontFamily: 'Gilroy',
                        fontWeight: FontWeight.w400,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Комментарий',
                        labelStyle: const TextStyle(
                          color: Color(0xFF95969C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                        ),
                        floatingLabelStyle: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 12,
                          fontFamily: 'Gilroy',
                        ),
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 10,
                        ),
                        enabledBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFFE4E5E6),
                            width: 1,
                          ),
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: Color(0xFF0C0C0C),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Вид посылки',
                          style: TextStyle(
                            color: Color(0xFF95969C),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Text(
                          '${_commentController.text.length}/$_maxCommentLength',
                          style: const TextStyle(
                            color: Color(0xFF95969C),
                            fontSize: 12,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Toggle: Без проезда пассажира
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_off_rounded,
                      size: 18,
                      color: Color(0xFF95969C),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(
                        () => _withoutPassenger = !_withoutPassenger,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 39,
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 2.5),
                        decoration: BoxDecoration(
                          color: _withoutPassenger
                              ? const Color(0xFF1EB74D)
                              : const Color(0xFFE4E5E6),
                          border: Border.all(
                            color: _withoutPassenger
                                ? const Color(0xFF1EB74D)
                                : const Color(0xFFD5D7DB),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(75),
                        ),
                        alignment: _withoutPassenger
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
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
              ),
              const SizedBox(height: 18),

              // CTA: Перейти к оплате
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: _canSubmit
                      ? ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(
                              PassengerSendParcelResult(
                                size: _selectedSize!,
                                comment: _commentController.text.trim(),
                                withoutPassenger: _withoutPassenger,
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
                            'Перейти к оплате',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontFamily: 'Gilroy',
                              fontWeight: FontWeight.w600,
                              height: 1.33,
                            ),
                          ),
                        )
                      : OutlinedButton(
                          onPressed: null,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: Color(0xFFE4E5E6),
                              width: 1,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Перейти к оплате',
                            style: TextStyle(
                              color: Color(0x7F0C0C0C),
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

  Widget _buildPointRow({
    required Widget indicator,
    required String label,
    double fontSize = 15,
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

  Widget _buildDashedConnector({double height = 14}) {
    return SizedBox(
      width: 10,
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          2,
          (_) => Container(
            width: 1.5,
            height: 3,
            color: const Color(0xFFCACBCE),
          ),
        ),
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
}

/// Vector illustration of a car trunk with a scaled parcel box (S / M / L)
class _TrunkParcelPainter extends CustomPainter {
  final String sizeCode;

  const _TrunkParcelPainter({required this.sizeCode});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.90),
        width: w * 0.72,
        height: h * 0.08,
      ),
      Paint()..color = const Color(0x22000000),
    );

    // Rear wheels
    final wheelPaint = Paint()..color = const Color(0xFF1F2124);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.73, w * 0.12, h * 0.17),
        const Radius.circular(2.5),
      ),
      wheelPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.74, h * 0.73, w * 0.12, h * 0.17),
        const Radius.circular(2.5),
      ),
      wheelPaint,
    );

    // Car body rear silhouette (olive/green hatchback)
    final bodyPaint = Paint()..color = const Color(0xFF4A6B2F);
    final bodyPath = Path()
      ..moveTo(w * 0.13, h * 0.78)
      ..lineTo(w * 0.15, h * 0.42)
      ..lineTo(w * 0.24, h * 0.22)
      ..lineTo(w * 0.76, h * 0.22)
      ..lineTo(w * 0.85, h * 0.42)
      ..lineTo(w * 0.87, h * 0.78)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Open tailgate lid lifted above
    final lidPaint = Paint()..color = const Color(0xFF365022);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.08, w * 0.56, h * 0.15),
        const Radius.circular(3),
      ),
      lidPaint,
    );
    // Tailgate rear window strip
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.11, w * 0.44, h * 0.08),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFF1D241C),
    );

    // Dark interior trunk cavity
    final cavityRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.21, h * 0.28, w * 0.58, h * 0.42),
      const Radius.circular(3),
    );
    canvas.drawRRect(cavityRect, Paint()..color = const Color(0xFF191B1E));

    // Rear bumper & license plate bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.13, h * 0.71, w * 0.74, h * 0.09),
        const Radius.circular(2.5),
      ),
      Paint()..color = const Color(0xFF33363A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.39, h * 0.735, w * 0.22, h * 0.045),
        const Radius.circular(1),
      ),
      Paint()..color = const Color(0xFFE9EAEC),
    );

    // Taillights
    final tailLightPaint = Paint()..color = const Color(0xFFD93838);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.145, h * 0.46, w * 0.055, h * 0.17),
        const Radius.circular(1.5),
      ),
      tailLightPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.80, h * 0.46, w * 0.055, h * 0.17),
        const Radius.circular(1.5),
      ),
      tailLightPaint,
    );

    // Kraft cardboard parcel box scaled by S / M / L
    late final double boxW;
    late final double boxH;
    switch (sizeCode) {
      case 'S':
        boxW = w * 0.20;
        boxH = h * 0.14;
        break;
      case 'M':
        boxW = w * 0.32;
        boxH = h * 0.24;
        break;
      case 'L':
      default:
        boxW = w * 0.48;
        boxH = h * 0.32;
        break;
    }

    final boxLeft = (w - boxW) / 2;
    final boxTop = h * 0.68 - boxH;
    final boxRect = Rect.fromLTWH(boxLeft, boxTop, boxW, boxH);

    // Box fill
    canvas.drawRRect(
      RRect.fromRectAndRadius(boxRect, const Radius.circular(1.5)),
      Paint()..color = const Color(0xFFCFA774),
    );
    // Box top shadow/flap line
    canvas.drawRect(
      Rect.fromLTWH(boxLeft, boxTop, boxW, boxH * 0.18),
      Paint()..color = const Color(0xFFDFBC8E),
    );
    // Center packing tape
    canvas.drawRect(
      Rect.fromLTWH(w * 0.5 - boxW * 0.09, boxTop, boxW * 0.18, boxH * 0.42),
      Paint()..color = const Color(0xFFA77E4F),
    );
  }

  @override
  bool shouldRepaint(covariant _TrunkParcelPainter oldDelegate) =>
      oldDelegate.sizeCode != sizeCode;
}
