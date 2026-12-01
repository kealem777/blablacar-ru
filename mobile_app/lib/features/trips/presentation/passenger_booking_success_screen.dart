import 'package:flutter/material.dart';

/// Screen: "Место забронировано" / "Бронь отменена" (Passenger Result Screen)
class PassengerBookingSuccessScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String primaryButtonLabel;
  final String? secondaryButtonLabel;
  final VoidCallback? onMyTripsTap;
  final VoidCallback? onMessageDriverTap;

  const PassengerBookingSuccessScreen({
    super.key,
    this.title = 'Место забронировано',
    this.subtitle =
        'Вы успешно забронировали место в поездке. Детали маршрута и данные водителя доступны в разделе «Мои поездки».',
    this.primaryButtonLabel = 'Мои поездки',
    this.secondaryButtonLabel = 'Написать водителю',
    this.onMyTripsTap,
    this.onMessageDriverTap,
  });

  factory PassengerBookingSuccessScreen.bookingCancelled({
    Key? key,
    int? refundAmount,
    VoidCallback? onHomeTap,
  }) {
    return PassengerBookingSuccessScreen(
      key: key,
      title: 'Бронь отменена',
      subtitle: refundAmount != null
          ? 'Заявка на возврат $refundAmount ₽ отправлена администратору. Деньги вернутся на ту же карту в течение 3 дней.'
          : 'Ваше бронирование успешно отменено.',
      primaryButtonLabel: 'На главную',
      secondaryButtonLabel: null,
      onMyTripsTap: onHomeTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 104,
                        height: 96,
                        child: CustomPaint(
                          painter: _SuccessConfettiCheckPainter(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 24,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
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
              ),
            ),

            // Bottom Actions
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + safeBottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: secondaryButtonLabel == null ? 48 : 44,
                    child: ElevatedButton(
                      onPressed: onMyTripsTap ??
                          () => Navigator.of(context).popUntil(
                                (route) => route.isFirst,
                              ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1EB74D),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        primaryButtonLabel,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: secondaryButtonLabel == null ? 15 : 13,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w600,
                          height: 1.33,
                        ),
                      ),
                    ),
                  ),
                  if (secondaryButtonLabel != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: onMessageDriverTap ??
                            () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Открытие чата с водителем'),
                                  backgroundColor: Color(0xFF1EB74D),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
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
                        child: Text(
                          secondaryButtonLabel!,
                          style: const TextStyle(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessConfettiCheckPainter extends CustomPainter {
  const _SuccessConfettiCheckPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer soft halo
    final haloPaint = Paint()
      ..color = const Color(0x337EEB42)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 32, haloPaint);

    // Inner green circle
    final circlePaint = Paint()
      ..color = const Color(0xFF1EB74D)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 19, circlePaint);

    // White checkmark
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkPath = Path()
      ..moveTo(center.dx - 7, center.dy + 0.5)
      ..lineTo(center.dx - 2, center.dy + 5.5)
      ..lineTo(center.dx + 8, center.dy - 5.5);
    canvas.drawPath(checkPath, checkPaint);

    // Confetti stars & dots
    final accentPaint = Paint()
      ..color = const Color(0xFF56C936)
      ..style = PaintingStyle.fill;

    _drawStar(canvas, Offset(center.dx - 32, center.dy - 26), 4.0, accentPaint);
    _drawStar(canvas, Offset(center.dx + 34, center.dy - 22), 5.0, accentPaint);
    _drawStar(canvas, Offset(center.dx - 24, center.dy + 34), 3.8, accentPaint);

    canvas.drawCircle(Offset(center.dx - 16, center.dy - 36), 2.0, accentPaint);
    canvas.drawCircle(Offset(center.dx + 22, center.dy - 32), 2.0, accentPaint);
    canvas.drawCircle(Offset(center.dx + 32, center.dy + 28), 2.0, accentPaint);
    canvas.drawCircle(Offset(center.dx - 36, center.dy + 18), 1.8, accentPaint);
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint p) {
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
