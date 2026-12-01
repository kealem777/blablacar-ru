import 'dart:math' as math;
import 'package:flutter/material.dart';

/// System Screen: Full-screen loading state
class AppLoadingScreen extends StatelessWidget {
  final Color backgroundColor;

  const AppLoadingScreen({
    super.key,
    this.backgroundColor = const Color(0xFFF1F2F3),
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: const Center(
        child: SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            strokeWidth: 3.5,
            strokeCap: StrokeCap.round,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1EB74D)),
          ),
        ),
      ),
    );
  }
}

/// System Screen: "Нет интернет-соединения"
class AppNoInternetScreen extends StatelessWidget {
  final VoidCallback? onRetry;

  const AppNoInternetScreen({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return _SystemErrorScreen(
      title: 'Нет интернет-соединения',
      subtitle:
          'Проверьте, включён ли Wi-Fi или мобильный интернет, и попробуйте снова.',
      buttonLabel: 'Обновить',
      onRetry: onRetry,
    );
  }
}

/// System Screen: "Не удалось выполнить действие"
class AppActionFailedScreen extends StatelessWidget {
  final VoidCallback? onRetry;
  final String title;
  final String subtitle;

  const AppActionFailedScreen({
    super.key,
    this.onRetry,
    this.title = 'Не удалось выполнить действие',
    this.subtitle =
        'Что-то пошло не так. Проверьте интернет и повторите попытку. Если ошибка останется — зайдите позже.',
  });

  @override
  Widget build(BuildContext context) {
    return _SystemErrorScreen(
      title: title,
      subtitle: subtitle,
      buttonLabel: 'Обновить',
      onRetry: onRetry,
    );
  }
}

class _SystemErrorScreen extends StatelessWidget {
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback? onRetry;

  const _SystemErrorScreen({
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    this.onRetry,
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
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 90,
                        height: 80,
                        child: CustomPaint(
                          painter: _NoInternetIllustrationPainter(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF0C0C0C),
                          fontSize: 17,
                          fontFamily: 'Gilroy',
                          fontWeight: FontWeight.w700,
                          height: 1.29,
                        ),
                      ),
                      const SizedBox(height: 4),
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
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onRetry ?? () => Navigator.of(context).maybePop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1EB74D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    buttonLabel,
                    style: const TextStyle(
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

class _NoInternetIllustrationPainter extends CustomPainter {
  const _NoInternetIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final fillGrey = Paint()
      ..color = const Color(0xFF95969C)
      ..style = PaintingStyle.fill;

    // Cloud silhouette
    final cloudPath = Path()
      ..moveTo(22, 54)
      ..quadraticBezierTo(12, 54, 12, 44)
      ..quadraticBezierTo(12, 35, 22, 34)
      ..quadraticBezierTo(25, 21, 39, 21)
      ..quadraticBezierTo(52, 21, 56, 32)
      ..quadraticBezierTo(68, 32, 68, 43)
      ..quadraticBezierTo(68, 54, 57, 54)
      ..close();
    canvas.drawPath(cloudPath, fillWhite);
    canvas.drawPath(cloudPath, stroke);

    // Wi-Fi arcs
    const wifiCenter = Offset(44, 62);
    for (final radius in [18.0, 12.0]) {
      canvas.drawArc(
        Rect.fromCircle(center: wifiCenter, radius: radius),
        -math.pi * 0.78,
        math.pi * 0.56,
        false,
        stroke,
      );
    }
    canvas.drawCircle(wifiCenter, 3.0, fillWhite);
    canvas.drawCircle(wifiCenter, 3.0, stroke);

    // Diagonal slash across Wi-Fi
    canvas.drawLine(const Offset(27, 42), const Offset(59, 68), stroke);

    // Exclamation circle badge (top-right of cloud)
    const badgeCenter = Offset(66, 39);
    canvas.drawCircle(badgeCenter, 12, fillWhite);
    canvas.drawCircle(badgeCenter, 12, stroke);
    canvas.drawCircle(badgeCenter, 9.5, fillGrey);
    final exclPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(badgeCenter.dx, badgeCenter.dy - 4.5),
      Offset(badgeCenter.dx, badgeCenter.dy + 1.0),
      exclPaint,
    );
    canvas.drawCircle(
      Offset(badgeCenter.dx, badgeCenter.dy + 4.5),
      1.2,
      fillWhite,
    );

    // Sparkles
    _drawSparkle(canvas, const Offset(18, 16), 3.0, stroke);
    _drawSparkle(canvas, const Offset(58, 11), 4.5, stroke);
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

/// System Screen: "Ваш аккаунт заблокирован" (Permanent/admin account ban)
class AppAccountBannedScreen extends StatelessWidget {
  final String title;
  final String subtitle;

  const AppAccountBannedScreen({
    super.key,
    this.title = 'Ваш аккаунт заблокирован',
    this.subtitle =
        'Мы ограничили доступ из-за нарушений условий использования',
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F3),
      body: Column(
        children: [
          // Top green brand header
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, topInset + 24, 16, 28),
            decoration: const BoxDecoration(
              color: Color(0xFF1EB74D),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo_pin.png',
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.location_on_rounded,
                    size: 44,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Путь',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),

          // Center car behind striped barrier
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 24,
                    ),
                    child: Image.asset(
                      'assets/images/car_largus_green.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.directions_car_rounded,
                        size: 120,
                        color: Color(0xFF95969C),
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24,
                  height: 160,
                  child: CustomPaint(
                    painter: _BarrierGatePainter(),
                  ),
                ),
              ],
            ),
          ),

          // Bottom dark rounded info sheet
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16, 32, 16, 24 + bottomInset),
            decoration: const BoxDecoration(
              color: Color(0xFF0C0C0C),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFF3F3F3),
                    fontSize: 15,
                    fontFamily: 'Gilroy',
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarrierGatePainter extends CustomPainter {
  const _BarrierGatePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Base pedestal
    final basePaint = Paint()..color = const Color(0xFF7B838A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, size.height - 22, 128, 18),
        const Radius.circular(6),
      ),
      basePaint,
    );

    // Barrier housing column (white front + grey side)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(24, size.height - 142, 68, 124),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFF4F5F6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(64, size.height - 134, 42, 116),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFF838B92),
    );

    // Red indicator strip on housing
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(32, size.height - 122, 10, 26),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFD93838),
    );

    // Striped barrier arm extending across
    final armTop = size.height - 112;
    const armHeight = 18.0;
    const armStart = 104.0;
    final armWidth = (size.width * 0.42).clamp(110.0, 180.0);
    final armRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(armStart, armTop, armWidth, armHeight),
      const Radius.circular(5),
    );

    canvas.save();
    canvas.clipRRect(armRect);
    canvas.drawRect(
      Rect.fromLTWH(armStart, armTop, armWidth, armHeight),
      Paint()..color = Colors.white,
    );
    final blackStripe = Paint()..color = const Color(0xFF1F2124);
    for (double x = armStart + 18; x < armStart + armWidth; x += 32) {
      canvas.drawRect(
        Rect.fromLTWH(x, armTop, 16, armHeight),
        blackStripe,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
