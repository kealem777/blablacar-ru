import 'package:flutter/material.dart';

enum PassengerDriverAcceptedAction {
  pay,
  cancelRequest,
}

/// Center Dialog: "Водитель принял заявку"
/// Shown to the passenger when the driver accepts their booking request.
/// Note: Per Spec 3 ("ОПЛАТУ НЕ ДЕЛАЕМ В ТЕСТОВОМ"), tapping "Перейти к оплате"
/// routes to the mock/test commission confirmation step.
Future<PassengerDriverAcceptedAction?> showPassengerDriverAcceptedDialog(
  BuildContext context,
) {
  return showDialog<PassengerDriverAcceptedAction>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _AcceptedMapPinPainter(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Водитель принял заявку',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 20,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Водитель подтвердил вашу заявку на поездку. Для завершения бронирования оплатите поездку.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext)
                    .pop(PassengerDriverAcceptedAction.pay),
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
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Navigator.of(dialogContext)
                    .pop(PassengerDriverAcceptedAction.cancelRequest),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1EB74D),
                  side: const BorderSide(
                    color: Color(0xFF1EB74D),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Отказаться от заявки',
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
        ),
      ),
    ),
  );
}

/// Center Dialog: "Отменить бронирование?"
/// Confirmation step when cancelling a driver-confirmed booking.
/// Returns `true` if user confirmed cancellation ("Отказаться от заявки"),
/// `false` if user tapped "Вернуться".
Future<bool?> showPassengerCancelBookingConfirmDialog(
  BuildContext context, {
  String title = 'Отменить бронирование?',
  String message =
      'Водитель уже подтвердил вашу заявку. Вы уверены, что хотите отказаться от поездки?',
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _AcceptedMapPinPainter(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 20,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EB74D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Вернуться',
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
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1EB74D),
                  side: const BorderSide(
                    color: Color(0xFF1EB74D),
                    width: 1,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Отказаться от заявки',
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
        ),
      ),
    ),
  );
}

/// Center Dialog: "Водитель отклонил заявку"
Future<void> showPassengerDriverRejectedDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 90,
              height: 80,
              child: CustomPaint(
                painter: _AcceptedMapPinPainter(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Водитель отклонил заявку',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 20,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'К сожалению, водитель отклонил вашу заявку на поездку. Вы можете выбрать другую поездку или создать собственную.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EB74D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Ок',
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
          ],
        ),
      ),
    ),
  );
}

/// Center Dialog: "Отменить бронирование?" with 30-day cancellation counter
/// and optional refund details when cancelling a paid booking
/// (Spec 6: 2 cancellations within 30 days -> 30-day account ban).
/// Returns `true` if user confirms cancellation, `false` if "Не отменять".
Future<bool?> showPassengerCancelWithLimitDialog(
  BuildContext context, {
  int cancellationsIn30Days = 1,
  int maxCancellations = 2,
  int? refundAmount,
  String refundTermLabel = 'до 3 дней',
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Отменить бронирование?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 20,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Две отмены в течение 30 дней приведут к автоматической блокировке аккаунта на 30 дней.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (refundAmount != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Возврат на карту',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 13,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.38,
                          ),
                        ),
                        Text(
                          '$refundAmount ₽',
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
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Срок зачисления',
                          style: TextStyle(
                            color: Color(0xFF0C0C0C),
                            fontSize: 13,
                            fontFamily: 'Gilroy',
                            fontWeight: FontWeight.w400,
                            height: 1.38,
                          ),
                        ),
                        Text(
                          refundTermLabel,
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
                    const SizedBox(height: 8),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Отмен за 30 дней',
                        style: TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w400,
                          height: 1.38,
                        ),
                      ),
                      Text(
                        '$cancellationsIn30Days / $maxCancellations',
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
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EB74D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Не отменять',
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
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEB4244),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  refundAmount != null
                      ? 'Да, отменить и вернуть деньги'
                      : 'Да, отменить',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w600,
                    height: 1.38,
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

/// Center Dialog: "Это может повлиять на ваш аккаунт"
/// Final warning shown when passenger already has 1 cancellation in the last 30 days
/// and cancelling this booking will trigger a 30-day ban.
/// Returns `true` if user taps "Всё равно отменить", `false` if "Не отменять".
Future<bool?> showPassengerSecondCancelBanWarningDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (dialogContext) => Dialog(
      backgroundColor: const Color(0xFFF1F2F3),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Это может повлиять на ваш аккаунт',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF0C0C0C),
                fontSize: 20,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w700,
                height: 1.20,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Вы уже отменили одну поездку за последние 30 дней. Бронирование новых поездок будет недоступно в течении 30 дней.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0x7F0C0C0C),
                fontSize: 15,
                fontFamily: 'Gilroy',
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x1EEBC942),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFDBB109),
                  width: 1,
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_rounded,
                    size: 22,
                    color: Color(0xFFDBB109),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'У вас уже была одна отмена за последние 30 дней',
                      style: TextStyle(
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
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EB74D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Не отменять',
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
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEB4244),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Всё равно отменить',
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
          ],
        ),
      ),
    ),
  );
}

class _AcceptedMapPinPainter extends CustomPainter {
  const _AcceptedMapPinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillLight = Paint()
      ..color = const Color(0xFFE4E5E6)
      ..style = PaintingStyle.fill;

    // Folded map body
    final mapPath = Path()
      ..moveTo(14, 34)
      ..lineTo(34, 28)
      ..lineTo(56, 35)
      ..lineTo(76, 29)
      ..lineTo(82, 66)
      ..lineTo(60, 72)
      ..lineTo(38, 65)
      ..lineTo(18, 71)
      ..close();
    canvas.drawPath(mapPath, fillWhite);
    canvas.drawPath(mapPath, stroke);

    canvas.drawLine(const Offset(34, 28), const Offset(38, 65), stroke);
    canvas.drawLine(const Offset(56, 35), const Offset(60, 72), stroke);
    canvas.drawLine(const Offset(22, 48), const Offset(76, 46), stroke);
    canvas.drawLine(const Offset(24, 58), const Offset(78, 56), stroke);

    // Location pin
    final pinPath = Path()
      ..moveTo(45, 50)
      ..cubicTo(45, 50, 31, 36, 31, 24)
      ..arcToPoint(
        const Offset(59, 24),
        radius: const Radius.circular(14),
        clockwise: true,
      )
      ..cubicTo(59, 36, 45, 50, 45, 50)
      ..close();
    canvas.drawPath(pinPath, fillWhite);
    canvas.drawPath(pinPath, stroke);
    canvas.drawCircle(const Offset(45, 24), 5.5, fillLight);
    canvas.drawCircle(const Offset(45, 24), 5.5, stroke);

    _drawSparkle(canvas, const Offset(18, 16), 4.0, stroke);
    _drawSparkle(canvas, const Offset(72, 18), 3.5, stroke);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
