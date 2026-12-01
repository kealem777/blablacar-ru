import 'package:flutter/material.dart';

/// Full-screen notice: "Аккаунт временно заблокирован"
/// Shown when a passenger cancels a 2nd booking within 30 days (Spec 6).
class PassengerAccountBlockedScreen extends StatelessWidget {
  final VoidCallback? onUnderstoodTap;

  const PassengerAccountBlockedScreen({
    super.key,
    this.onUnderstoodTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 100,
                      height: 100,
                      child: CustomPaint(
                        painter: _BlockedCrossConfettiPainter(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Аккаунт временно заблокирован',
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
                    const Text(
                      'Вы отменили две поездки за последние 30 дней. Бронирование новых поездок временно недоступно',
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
                              'Информация о блокировке передана администратору приложения',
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
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onUnderstoodTap ??
                      () => Navigator.of(context)
                          .popUntil((route) => route.isFirst),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1EB74D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Понятно',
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
          ],
        ),
      ),
    );
  }
}

class _BlockedCrossConfettiPainter extends CustomPainter {
  const _BlockedCrossConfettiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer soft red halo (64x64)
    canvas.drawCircle(
      center,
      32,
      Paint()..color = const Color(0x1EEB4245),
    );

    // Inner solid red circle (36x36)
    canvas.drawCircle(
      center,
      18,
      Paint()..color = const Color(0xFFEB4244),
    );

    // White X mark
    final crossPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx - 5.5, center.dy - 5.5),
      Offset(center.dx + 5.5, center.dy + 5.5),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx + 5.5, center.dy - 5.5),
      Offset(center.dx - 5.5, center.dy + 5.5),
      crossPaint,
    );

    // Decorative red sparkles & dots
    final red = Paint()..color = const Color(0xFFEB4244);
    final softRed = Paint()..color = const Color(0x66EB4244);

    _drawStar(canvas, Offset(center.dx - 30, center.dy - 26), 4.0, red);
    _drawStar(canvas, Offset(center.dx + 34, center.dy - 22), 5.0, red);
    _drawStar(canvas, Offset(center.dx - 20, center.dy + 34), 3.8, red);

    canvas.drawCircle(Offset(center.dx - 14, center.dy - 36), 2.0, red);
    canvas.drawCircle(Offset(center.dx + 22, center.dy - 32), 1.6, red);
    canvas.drawCircle(Offset(center.dx + 38, center.dy - 6), 1.4, softRed);
    canvas.drawCircle(Offset(center.dx - 36, center.dy + 22), 1.8, red);
    canvas.drawCircle(Offset(center.dx + 30, center.dy + 30), 2.0, red);
    canvas.drawCircle(Offset(center.dx - 38, center.dy - 4), 1.4, softRed);
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
