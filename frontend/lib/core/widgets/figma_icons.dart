import 'package:flutter/material.dart';

/// Набор векторных иконок, отрисованных точно по макетам Figma
/// (`TabBar` + список разделов в `Мой профиль`).
enum FigmaIconKind {
  car,
  ordersBox,
  chats,
  profile,
  switchRole,
  map,
  clipboard,
  alertCircle,
  bell,
  wallet,
  smartphone,
}

class FigmaIcon extends StatelessWidget {
  final FigmaIconKind kind;
  final double size;
  final Color color;

  const FigmaIcon({
    super.key,
    required this.kind,
    this.size = 24,
    this.color = const Color(0xFF757575),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FigmaIconPainter(kind: kind, color: color),
      ),
    );
  }
}

class _FigmaIconPainter extends CustomPainter {
  final FigmaIconKind kind;
  final Color color;

  const _FigmaIconPainter({
    required this.kind,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    switch (kind) {
      case FigmaIconKind.car:
        _drawCar(canvas, w, h, paint);
        break;
      case FigmaIconKind.ordersBox:
        _drawOrdersBox(canvas, w, h, paint);
        break;
      case FigmaIconKind.chats:
        _drawChats(canvas, w, h, paint);
        break;
      case FigmaIconKind.profile:
        _drawProfile(canvas, w, h, paint);
        break;
      case FigmaIconKind.switchRole:
        _drawSwitchRole(canvas, w, h, paint);
        break;
      case FigmaIconKind.map:
        _drawMap(canvas, w, h, paint);
        break;
      case FigmaIconKind.clipboard:
        _drawClipboard(canvas, w, h, paint);
        break;
      case FigmaIconKind.alertCircle:
        _drawAlertCircle(canvas, w, h, paint);
        break;
      case FigmaIconKind.bell:
        _drawBell(canvas, w, h, paint);
        break;
      case FigmaIconKind.wallet:
        _drawWallet(canvas, w, h, paint);
        break;
      case FigmaIconKind.smartphone:
        _drawSmartphone(canvas, w, h, paint);
        break;
    }
  }

  void _drawCar(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    // Left wheel
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.72, w * 0.14, h * 0.16),
      Radius.circular(w * 0.05),
    ));
    // Right wheel
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.72, h * 0.72, w * 0.14, h * 0.16),
      Radius.circular(w * 0.05),
    ));
    // Main car front silhouette (mirrors + roof + bumper)
    final body = Path()
      ..moveTo(w * 0.25, h * 0.18)
      ..quadraticBezierTo(w * 0.50, h * 0.15, w * 0.75, h * 0.18)
      ..lineTo(w * 0.84, h * 0.43)
      ..lineTo(w * 0.91, h * 0.43)
      ..quadraticBezierTo(w * 0.94, h * 0.43, w * 0.94, h * 0.49)
      ..lineTo(w * 0.90, h * 0.51)
      ..lineTo(w * 0.90, h * 0.72)
      ..quadraticBezierTo(w * 0.90, h * 0.76, w * 0.85, h * 0.76)
      ..lineTo(w * 0.15, h * 0.76)
      ..quadraticBezierTo(w * 0.10, h * 0.76, w * 0.10, h * 0.72)
      ..lineTo(w * 0.10, h * 0.51)
      ..lineTo(w * 0.06, h * 0.49)
      ..quadraticBezierTo(w * 0.06, h * 0.43, w * 0.09, h * 0.43)
      ..lineTo(w * 0.16, h * 0.43)
      ..close();
    p.addPath(body, Offset.zero);

    // Windshield cutout
    final glass = Path()
      ..moveTo(w * 0.28, h * 0.25)
      ..lineTo(w * 0.72, h * 0.25)
      ..lineTo(w * 0.78, h * 0.44)
      ..lineTo(w * 0.22, h * 0.44)
      ..close();
    p.addPath(glass, Offset.zero);

    // Left & right round headlights cutout
    p.addOval(Rect.fromCircle(center: Offset(w * 0.24, h * 0.59), radius: w * 0.07));
    p.addOval(Rect.fromCircle(center: Offset(w * 0.76, h * 0.59), radius: w * 0.07));
    canvas.drawPath(p, paint);
  }

  void _drawOrdersBox(Canvas canvas, double w, double h, Paint paint) {
    // 3D isometric parcel box (outer hexagon minus crisp seam lines & top tape)
    final outer = Path()
      ..moveTo(w * 0.50, h * 0.10)
      ..lineTo(w * 0.87, h * 0.29)
      ..lineTo(w * 0.87, h * 0.71)
      ..lineTo(w * 0.50, h * 0.90)
      ..lineTo(w * 0.13, h * 0.71)
      ..lineTo(w * 0.13, h * 0.29)
      ..close();
    canvas.drawPath(outer, paint);

    // Crisp seam lines + tape strip carved out in light stroke
    final cutPaint = Paint()
      ..color = const Color(0xFFF1F2F3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final seams = Path()
      ..moveTo(w * 0.13, h * 0.29)
      ..lineTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.87, h * 0.29)
      ..moveTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.50, h * 0.90)
      // Diagonal parcel tape on top face
      ..moveTo(w * 0.31, h * 0.195)
      ..lineTo(w * 0.69, h * 0.385);
    canvas.drawPath(seams, cutPaint);
  }

  void _drawChats(Canvas canvas, double w, double h, Paint paint) {
    // Front rounded rectangle bubble with centered triangular bottom tail
    final frontBubble = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.27, w * 0.68, h * 0.49),
        Radius.circular(w * 0.17),
      ));
    frontBubble.moveTo(w * 0.34, h * 0.74);
    frontBubble.lineTo(w * 0.42, h * 0.89);
    frontBubble.lineTo(w * 0.50, h * 0.74);
    frontBubble.close();

    // Expanded front halo to carve a razor-sharp transparent gap out of back bubble
    final haloGap = w * 0.065;
    final frontHalo = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(
          w * 0.08 - haloGap,
          h * 0.27 - haloGap,
          w * 0.68 + haloGap * 2,
          h * 0.49 + haloGap * 2,
        ),
        Radius.circular(w * 0.17 + haloGap),
      ));

    // Back overlapping rounded bubble (top-right)
    final backRaw = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.25, h * 0.11, w * 0.67, h * 0.49),
        Radius.circular(w * 0.17),
      ));
    final backCropped = Path.combine(PathOperation.difference, backRaw, frontHalo);
    canvas.drawPath(backCropped, paint);

    // Front bubble with 3 crisp circular dot cutouts
    final frontCut = Path()..fillType = PathFillType.evenOdd;
    frontCut.addPath(frontBubble, Offset.zero);
    for (final dx in [0.26, 0.42, 0.58]) {
      frontCut.addOval(
        Rect.fromCircle(center: Offset(w * dx, h * 0.515), radius: w * 0.048),
      );
    }
    canvas.drawPath(frontCut, paint);
  }

  void _drawProfile(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    // Outer filled circle
    p.addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: w * 0.44));
    // Cutout: head
    p.addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.38), radius: w * 0.145));
    // Cutout: rounded shoulders
    p.addRRect(RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.25, h * 0.58, w * 0.50, h * 0.25),
      topLeft: Radius.circular(w * 0.25),
      topRight: Radius.circular(w * 0.25),
      bottomLeft: Radius.circular(w * 0.18),
      bottomRight: Radius.circular(w * 0.18),
    ));
    canvas.drawPath(p, paint);
  }

  void _drawSwitchRole(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    // Rounded badge card
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.22, w * 0.80, h * 0.56),
      Radius.circular(w * 0.12),
    ));
    // Left mini person head + body cutout
    p.addOval(Rect.fromCircle(center: Offset(w * 0.31, h * 0.42), radius: w * 0.068));
    p.addRRect(RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.21, h * 0.52, w * 0.20, h * 0.13),
      topLeft: Radius.circular(w * 0.08),
      topRight: Radius.circular(w * 0.08),
      bottomLeft: Radius.circular(w * 0.03),
      bottomRight: Radius.circular(w * 0.03),
    ));
    // Right 2 horizontal text lines cutout
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.50, h * 0.39, w * 0.27, h * 0.07),
      Radius.circular(w * 0.03),
    ));
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.50, h * 0.54, w * 0.20, h * 0.07),
      Radius.circular(w * 0.03),
    ));
    canvas.drawPath(p, paint);
  }

  void _drawMap(Canvas canvas, double w, double h, Paint paint) {
    // 3-panel solid trifold map
    final left = Path()
      ..moveTo(w * 0.12, h * 0.24)
      ..lineTo(w * 0.35, h * 0.16)
      ..lineTo(w * 0.35, h * 0.76)
      ..lineTo(w * 0.12, h * 0.84)
      ..close();
    final mid = Path()
      ..moveTo(w * 0.39, h * 0.16)
      ..lineTo(w * 0.61, h * 0.24)
      ..lineTo(w * 0.61, h * 0.84)
      ..lineTo(w * 0.39, h * 0.76)
      ..close();
    final right = Path()
      ..moveTo(w * 0.65, h * 0.24)
      ..lineTo(w * 0.88, h * 0.16)
      ..lineTo(w * 0.88, h * 0.76)
      ..lineTo(w * 0.65, h * 0.84)
      ..close();
    canvas.drawPath(left, paint);
    canvas.drawPath(mid, paint);
    canvas.drawPath(right, paint);
  }

  void _drawClipboard(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    // Clipboard body
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.18, w * 0.60, h * 0.72),
      Radius.circular(w * 0.10),
    ));
    // Top clip
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.10, w * 0.28, h * 0.13),
      Radius.circular(w * 0.05),
    ));
    // Cutout 3 lines inside clipboard
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.32, h * 0.39, w * 0.36, h * 0.07),
      Radius.circular(w * 0.03),
    ));
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.32, h * 0.54, w * 0.36, h * 0.07),
      Radius.circular(w * 0.03),
    ));
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.32, h * 0.69, w * 0.24, h * 0.07),
      Radius.circular(w * 0.03),
    ));
    canvas.drawPath(p, paint);
  }

  void _drawAlertCircle(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    p.addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.5), radius: w * 0.42));
    // Exclamation stem
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.455, h * 0.27, w * 0.09, h * 0.27),
      Radius.circular(w * 0.045),
    ));
    // Dot
    p.addOval(Rect.fromCircle(center: Offset(w * 0.5, h * 0.66), radius: w * 0.052));
    canvas.drawPath(p, paint);
  }

  void _drawBell(Canvas canvas, double w, double h, Paint paint) {
    final bell = Path()
      ..moveTo(w * 0.50, h * 0.12)
      ..cubicTo(w * 0.31, h * 0.12, w * 0.24, h * 0.28, w * 0.24, h * 0.48)
      ..lineTo(w * 0.16, h * 0.68)
      ..quadraticBezierTo(w * 0.15, h * 0.74, w * 0.22, h * 0.74)
      ..lineTo(w * 0.78, h * 0.74)
      ..quadraticBezierTo(w * 0.85, h * 0.74, w * 0.84, h * 0.68)
      ..lineTo(w * 0.76, h * 0.48)
      ..cubicTo(w * 0.76, h * 0.28, w * 0.69, h * 0.12, w * 0.50, h * 0.12)
      ..close();
    canvas.drawPath(bell, paint);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.76), width: w * 0.20, height: h * 0.18),
      0,
      3.14159,
      true,
      paint,
    );
  }

  void _drawWallet(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    // Wallet body
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.26, w * 0.72, h * 0.56),
      Radius.circular(w * 0.12),
    ));
    // Right card/clasp tab on front edge
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.64, h * 0.45, w * 0.24, h * 0.20),
      Radius.circular(w * 0.08),
    ));
    // Cutout clasp dot
    p.addOval(Rect.fromCircle(center: Offset(w * 0.72, h * 0.55), radius: w * 0.045));
    // Top pocket ridge
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.16, w * 0.54, h * 0.08),
      Radius.circular(w * 0.04),
    ));
    canvas.drawPath(p, paint);
  }

  void _drawSmartphone(Canvas canvas, double w, double h, Paint paint) {
    final p = Path()..fillType = PathFillType.evenOdd;
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.10, w * 0.52, h * 0.80),
      Radius.circular(w * 0.11),
    ));
    // Subtle pill at bottom matching Figma mobile icon
    p.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.42, h * 0.76, w * 0.16, h * 0.055),
      Radius.circular(w * 0.03),
    ));
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant _FigmaIconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
