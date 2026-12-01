import 'package:flutter/material.dart';

/// Shows the Figma-matched "Новый отклик" center dialog when a passenger
/// requests to join the driver's trip.
Future<void> showDriverNewResponseDialog(
  BuildContext context, {
  VoidCallback? onGoToResponse,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0x660C0C0C),
    builder: (ctx) {
      return Dialog(
        backgroundColor: const Color(0xFFF1F2F3),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Folded map with pin & sparkles illustration (90x80)
              const SizedBox(
                width: 90,
                height: 80,
                child: CustomPaint(
                  painter: _MapPinIllustrationPainter(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Новый отклик',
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
                'Пассажир хочет присоединиться к вашей поездке. Ожидается ваше решение.',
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
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onGoToResponse?.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1EB74D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Перейти к отклику',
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
            ],
          ),
        ),
      );
    },
  );
}

class _MapPinIllustrationPainter extends CustomPainter {
  const _MapPinIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillLightGrey = Paint()
      ..color = const Color(0xFFE4E5E6)
      ..style = PaintingStyle.fill;

    // 3-panel folded map
    final leftPanel = Path()
      ..moveTo(14, 34)
      ..lineTo(34, 28)
      ..lineTo(38, 66)
      ..lineTo(18, 72)
      ..close();

    final midPanel = Path()
      ..moveTo(34, 28)
      ..lineTo(56, 34)
      ..lineTo(60, 72)
      ..lineTo(38, 66)
      ..close();

    final rightPanel = Path()
      ..moveTo(56, 34)
      ..lineTo(74, 28)
      ..lineTo(78, 66)
      ..lineTo(60, 72)
      ..close();

    canvas.drawPath(leftPanel, fillWhite);
    canvas.drawPath(midPanel, fillLightGrey);
    canvas.drawPath(rightPanel, fillWhite);

    canvas.drawPath(leftPanel, strokePaint);
    canvas.drawPath(midPanel, strokePaint);
    canvas.drawPath(rightPanel, strokePaint);

    // Subtle map road lines
    final roadPaint = Paint()
      ..color = const Color(0xFFCACBCE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(21, 52), const Offset(35, 48), roadPaint);
    canvas.drawLine(const Offset(40, 56), const Offset(57, 52), roadPaint);
    canvas.drawLine(const Offset(60, 44), const Offset(75, 42), roadPaint);

    // Location pin in center
    final pinPath = Path()
      ..moveTo(46, 52)
      ..quadraticBezierTo(31, 37, 31, 26)
      ..arcToPoint(
        const Offset(61, 26),
        radius: const Radius.circular(15),
        clockwise: true,
      )
      ..quadraticBezierTo(61, 37, 46, 52)
      ..close();

    canvas.drawPath(pinPath, fillWhite);
    canvas.drawPath(pinPath, strokePaint);

    // Inner circle of pin
    canvas.drawCircle(const Offset(46, 26), 6, fillLightGrey);
    canvas.drawCircle(const Offset(46, 26), 6, strokePaint);

    // Sparkles (4-point stars)
    _drawSparkle(canvas, const Offset(16, 16), 5.5, strokePaint);
    _drawSparkle(canvas, const Offset(74, 20), 4.5, strokePaint);
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
