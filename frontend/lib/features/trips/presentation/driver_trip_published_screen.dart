import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blablacar_ru/features/trips/domain/trip_creation_draft.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_return_trip_screen.dart';
import 'package:blablacar_ru/features/trips/presentation/driver_my_orders_screen.dart';

class DriverTripPublishedScreen extends StatelessWidget {
  final TripCreationDraft draft;

  const DriverTripPublishedScreen({
    super.key,
    required this.draft,
  });

  void _showLimitReachedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: 343,
          padding: const EdgeInsets.all(16),
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 24h illustration
              SizedBox(
                width: 79,
                height: 61,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: ShapeDecoration(
                        shape: CircleBorder(
                          side: BorderSide(
                            width: 2,
                            color: const Color(0xFF0C0C0C).withOpacity(0.4),
                          ),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '24',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 16,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 4,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFF94C4C),
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Достигнут лимит на сегодня',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0C0C0C),
                  fontSize: 18,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w700,
                  height: 1.22,
                ),
              ),
              const SizedBox(height: 8),

              const Text(
                'На легковой автомобиль можно опубликовать не более 1 поездки в сутки в двух направлениях (туда и обратно).\nСегодня у вас уже 2 публикации.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0x7F0C0C0C),
                  fontSize: 13,
                  fontFamily: 'Gilroy',
                  fontWeight: FontWeight.w400,
                  height: 1.38,
                ),
              ),
              const SizedBox(height: 16),

              // Progress 1: Туда 1/1
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Туда',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '1/ 1',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    height: 7,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Progress 2: Обратно 1/1
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Обратно',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        '1/ 1',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    height: 7,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Button: Сохранить как шаблон
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Маршрут сохранен в шаблоны!'),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: const Color(0xFF1EB74D),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Сохранить как шаблон',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Button: Отмена
              InkWell(
                onTap: () => Navigator.pop(ctx),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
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
                    style: TextStyle(
                      color: Color(0xFF1EB74D),
                      fontSize: 15,
                      fontFamily: 'Gilroy',
                      fontWeight: FontWeight.w600,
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

  void _onAddReturnTrip(BuildContext context) {
    if (draft.isRoundTrip || draft.publishedTripsToday >= 2) {
      _showLimitReachedDialog(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DriverReturnTripScreen(draft: draft),
      ),
    );
  }

  void _onViewMyOrders(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DriverMyOrdersScreen(draft: draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBothTrips = draft.isRoundTrip || draft.publishedTripsToday >= 2;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0xFFF1F2F3),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F2F3),
        body: SafeArea(
          child: Column(
            children: [
              // Main content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Spacer(),

                      // Success badge with light green halo & check icon
                      Container(
                        width: 64,
                        height: 64,
                        decoration: ShapeDecoration(
                          color: const Color(0x337EEB42),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1EB74D),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Title: "Заказ опубликован!"
                      const Text(
                        'Заказ опубликован!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 24,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Subtitle
                      const Text(
                        'Пассажиры уже видят ваш заказ. Ждём отклик!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Card: Лимит публикаций matching Figma pixel-perfect
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: ShapeDecoration(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isBothTrips
                            ? _buildBothTripsLimitCard()
                            : _buildSingleTripLimitCard(),
                      ),

                      const Spacer(),
                    ],
                  ),
                ),
              ),

              // Bottom Actions matching Figma pixel-perfect
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isBothTrips) ...[
                      // Single Button: "Мои заказы" (height 48, #1EB74D, 15px w600)
                      InkWell(
                        onTap: () => _onViewMyOrders(context),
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
                            'Мои заказы',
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
                    ] else ...[
                      // Button 1: "Добавить обратный маршрут"
                      InkWell(
                        onTap: () => _onAddReturnTrip(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: const Color(0xFF1EB74D),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Добавить обратный маршрут',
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
                      const SizedBox(height: 8),

                      // Button 2: "Смотреть мои заказы"
                      InkWell(
                        onTap: () => _onViewMyOrders(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          alignment: Alignment.center,
                          decoration: ShapeDecoration(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(
                                width: 1,
                                color: Color(0xFF1EB74D),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Смотреть мои заказы',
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
                    ],
                    const SizedBox(height: 8),

                    // Home indicator
                    Container(
                      width: 139,
                      height: 5,
                      margin: const EdgeInsets.symmetric(vertical: 8),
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

  Widget _buildBothTripsLimitCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'Лимит публикаций',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w600,
              height: 1.33,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Column 1: Сегодня 2 / 2
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Сегодня',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                      Text(
                        '2 / 2',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Progress 100%
                  Container(
                    width: double.infinity,
                    height: 7,
                    decoration: ShapeDecoration(
                      color: const Color(0xFF1EB74D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),

            // Column 2: На неделе 3 / 10
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'На неделе',
                        style: TextStyle(
                          color: Color(0x7F0C0C0C),
                          fontSize: 15,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                        ),
                      ),
                      Text(
                        '${draft.publishedTripsThisWeek} / 10',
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
                  const SizedBox(height: 12),
                  // Progress 30%
                  Container(
                    width: double.infinity,
                    height: 7,
                    decoration: ShapeDecoration(
                      color: const Color(0xFFF1F2F3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor:
                            (draft.publishedTripsThisWeek / 10.0).clamp(0.0, 1.0),
                        child: Container(
                          height: 7,
                          decoration: ShapeDecoration(
                            color: const Color(0xFF1EB74D),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100),
                            ),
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
      ],
    );
  }

  Widget _buildSingleTripLimitCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: Text(
            'Лимит публикаций',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF0C0C0C),
              fontSize: 15,
              fontFamily: 'Gilroy',
              fontWeight: FontWeight.w600,
              height: 1.33,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Item 1: Туда (1/1)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Туда',
                  style: TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
                Text(
                  '1/ 1',
                  style: TextStyle(
                    color: Color(0xFF0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Green progress bar (100%)
            Container(
              width: double.infinity,
              height: 7,
              decoration: ShapeDecoration(
                color: const Color(0xFF1EB74D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Item 2: Обратно (0/1)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Обратно',
                  style: TextStyle(
                    color: Color(0x7F0C0C0C),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
                Text(
                  draft.isRoundTrip ? '1/ 1' : '0/ 1',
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
            const SizedBox(height: 8),

            // Grey / Green progress bar
            Container(
              width: double.infinity,
              height: 7,
              decoration: ShapeDecoration(
                color: draft.isRoundTrip
                    ? const Color(0xFF1EB74D)
                    : const Color(0xFFC8C8C8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
