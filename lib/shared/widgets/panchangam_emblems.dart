import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum PanchangamEmblemType {
  tithi,
  nakshatram,
  yogam,
  karanam,
  amirthadiYogam,
  chandrashtamam,
  calendar,
  panchangamBook,
  muhurthamLamp,
  templeFestivals,
  nationalHoliday,
  governmentHoliday,
  christianFestival,
  muslimFestival,
  jainFestival,
}

/// Crisp, culturally authentic custom-painted vector emblems for Tamil
/// Panchangam elements and navigation tiles (never cropped or blurry).
class PanchangamEmblem extends StatelessWidget {
  const PanchangamEmblem({
    super.key,
    required this.type,
    required this.accentColor,
    this.size = 40,
  });

  final PanchangamEmblemType type;
  final Color accentColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha: isDark ? 0.24 : 0.14),
            accentColor.withValues(alpha: isDark ? 0.12 : 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.28),
          width: 1,
        ),
      ),
      padding: EdgeInsets.all(size * 0.18),
      child: CustomPaint(
        painter: _EmblemPainter(type: type, color: accentColor),
      ),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  _EmblemPainter({required this.type, required this.color});

  final PanchangamEmblemType type;
  final Color color;

  static const Color _gold = Color(0xFFD9941E);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    switch (type) {
      case PanchangamEmblemType.tithi:
        _paintTithiMoon(canvas, center, w);
      case PanchangamEmblemType.nakshatram:
        _paintNakshatraStar(canvas, center, w);
      case PanchangamEmblemType.yogam:
        _paintLotus(canvas, w, h);
      case PanchangamEmblemType.karanam:
        _paintTimeVessel(canvas, w, h);
      case PanchangamEmblemType.amirthadiYogam:
        _paintKalash(canvas, w, h);
      case PanchangamEmblemType.chandrashtamam:
        _paintMoonShield(canvas, center, w, h);
      case PanchangamEmblemType.calendar:
        _paintCalendarSheet(canvas, w, h);
      case PanchangamEmblemType.panchangamBook:
        _paintOlaiChuvadi(canvas, w, h);
      case PanchangamEmblemType.muhurthamLamp:
        _paintDiyaLamp(canvas, w, h);
      case PanchangamEmblemType.templeFestivals:
        _paintTempleGopuram(canvas, w, h);
      case PanchangamEmblemType.nationalHoliday:
        _paintAshokaChakra(canvas, center, w);
      case PanchangamEmblemType.governmentHoliday:
        _paintGovtBuilding(canvas, w, h);
      case PanchangamEmblemType.christianFestival:
        _paintCross(canvas, w, h);
      case PanchangamEmblemType.muslimFestival:
        _paintCrescentStar(canvas, center, w);
      case PanchangamEmblemType.jainFestival:
        _paintDharmaWheel(canvas, center, w);
    }
  }

  void _paintTithiMoon(Canvas canvas, Offset center, double w) {
    final moonPaint = Paint()..color = color;
    final path = Path()
      ..addOval(Rect.fromCircle(center: center, radius: w * 0.4));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx + w * 0.17, center.dy - w * 0.08),
          radius: w * 0.33,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, path, cut),
      moonPaint,
    );
    // Small companion star
    _drawStar(
      canvas,
      Offset(center.dx + w * 0.25, center.dy - w * 0.16),
      w * 0.12,
      _gold,
      4,
    );
  }

  void _paintNakshatraStar(Canvas canvas, Offset center, double w) {
    _drawStar(canvas, center, w * 0.46, color, 8);
    canvas.drawCircle(center, w * 0.13, Paint()..color = _gold);
  }

  void _drawStar(
    Canvas canvas,
    Offset center,
    double outerR,
    Color fillColor,
    int points,
  ) {
    final innerR = outerR * 0.45;
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = (i * math.pi / points) - math.pi / 2;
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fillColor);
  }

  void _paintLotus(Canvas canvas, double w, double h) {
    final paint = Paint()..color = color;
    // Center petal
    final centerPetal = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..quadraticBezierTo(w * 0.72, h * 0.42, w * 0.5, h * 0.78)
      ..quadraticBezierTo(w * 0.28, h * 0.42, w * 0.5, h * 0.1);
    canvas.drawPath(centerPetal, paint);

    // Left & right petals
    final leftPetal = Path()
      ..moveTo(w * 0.14, h * 0.34)
      ..quadraticBezierTo(w * 0.36, h * 0.42, w * 0.48, h * 0.78)
      ..quadraticBezierTo(w * 0.16, h * 0.72, w * 0.14, h * 0.34);
    final rightPetal = Path()
      ..moveTo(w * 0.86, h * 0.34)
      ..quadraticBezierTo(w * 0.64, h * 0.42, w * 0.52, h * 0.78)
      ..quadraticBezierTo(w * 0.84, h * 0.72, w * 0.86, h * 0.34);
    final sidePaint = Paint()..color = color.withValues(alpha: 0.75);
    canvas.drawPath(leftPetal, sidePaint);
    canvas.drawPath(rightPetal, sidePaint);

    // Gold base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, h * 0.82, w * 0.6, h * 0.1),
        const Radius.circular(4),
      ),
      Paint()..color = _gold,
    );
  }

  void _paintTimeVessel(Canvas canvas, double w, double h) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.22, h * 0.14), Offset(w * 0.78, h * 0.14), stroke);
    canvas.drawLine(Offset(w * 0.22, h * 0.86), Offset(w * 0.78, h * 0.86), stroke);

    final topGlass = Path()
      ..moveTo(w * 0.28, h * 0.16)
      ..lineTo(w * 0.72, h * 0.16)
      ..lineTo(w * 0.52, h * 0.48)
      ..lineTo(w * 0.48, h * 0.48)
      ..close();
    final bottomGlass = Path()
      ..moveTo(w * 0.48, h * 0.52)
      ..lineTo(w * 0.52, h * 0.52)
      ..lineTo(w * 0.72, h * 0.84)
      ..lineTo(w * 0.28, h * 0.84)
      ..close();
    canvas.drawPath(topGlass, Paint()..color = color.withValues(alpha: 0.85));
    canvas.drawPath(bottomGlass, Paint()..color = _gold);
  }

  void _paintKalash(Canvas canvas, double w, double h) {
    // Leaves
    final leafPaint = Paint()..color = const Color(0xFF1E7E48);
    final leftLeaf = Path()
      ..moveTo(w * 0.44, h * 0.34)
      ..quadraticBezierTo(w * 0.18, h * 0.16, w * 0.22, h * 0.36)
      ..close();
    final rightLeaf = Path()
      ..moveTo(w * 0.56, h * 0.34)
      ..quadraticBezierTo(w * 0.82, h * 0.16, w * 0.78, h * 0.36)
      ..close();
    canvas.drawPath(leftLeaf, leafPaint);
    canvas.drawPath(rightLeaf, leafPaint);

    // Coconut
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.26),
      w * 0.15,
      Paint()..color = const Color(0xFF7D4E24),
    );
    // Brass pot
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.64),
        width: w * 0.56,
        height: h * 0.46,
      ),
      Paint()..color = color,
    );
    // Neck rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.36, w * 0.36, h * 0.1),
        const Radius.circular(3),
      ),
      Paint()..color = _gold,
    );
  }

  void _paintMoonShield(Canvas canvas, Offset center, double w, double h) {
    final shield = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..lineTo(w * 0.86, h * 0.24)
      ..quadraticBezierTo(w * 0.84, h * 0.68, w * 0.5, h * 0.92)
      ..quadraticBezierTo(w * 0.16, h * 0.68, w * 0.14, h * 0.24)
      ..close();
    canvas.drawPath(shield, Paint()..color = color);

    // Crescent inside shield
    final moonCenter = Offset(w * 0.48, h * 0.5);
    final moon = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: w * 0.19));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(moonCenter.dx + w * 0.09, moonCenter.dy - w * 0.04),
          radius: w * 0.16,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, moon, cut),
      Paint()..color = const Color(0xFFFFE4A3),
    );
  }

  void _paintCalendarSheet(Canvas canvas, double w, double h) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.76, h * 0.7),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = color.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Top header bar
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.12, h * 0.18, w * 0.76, h * 0.22),
        topLeft: const Radius.circular(5),
        topRight: const Radius.circular(5),
      ),
      Paint()..color = color,
    );
    // Rings
    final ringPaint = Paint()
      ..color = _gold
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.34, h * 0.1), Offset(w * 0.34, h * 0.24), ringPaint);
    canvas.drawLine(Offset(w * 0.66, h * 0.1), Offset(w * 0.66, h * 0.24), ringPaint);
    // Date dot/square
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.36, h * 0.52, w * 0.28, h * 0.22),
        const Radius.circular(3),
      ),
      Paint()..color = color,
    );
  }

  void _paintOlaiChuvadi(Canvas canvas, double w, double h) {
    // Stacked palm-leaf manuscript slats
    for (int i = 0; i < 3; i++) {
      final y = h * (0.22 + i * 0.2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.1, y, w * 0.8, h * 0.16),
          const Radius.circular(4),
        ),
        Paint()..color = (i == 1 ? _gold : color),
      );
    }
    // Binding cord holes
    final cordPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.28, h * 0.5), w * 0.05, cordPaint);
    canvas.drawCircle(Offset(w * 0.72, h * 0.5), w * 0.05, cordPaint);
  }

  void _paintDiyaLamp(Canvas canvas, double w, double h) {
    // Flame
    final flame = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..quadraticBezierTo(w * 0.66, h * 0.3, w * 0.5, h * 0.44)
      ..quadraticBezierTo(w * 0.34, h * 0.3, w * 0.5, h * 0.08);
    canvas.drawPath(flame, Paint()..color = _gold);

    // Lamp bowl
    final bowl = Path()
      ..moveTo(w * 0.18, h * 0.5)
      ..lineTo(w * 0.82, h * 0.5)
      ..quadraticBezierTo(w * 0.74, h * 0.74, w * 0.5, h * 0.74)
      ..quadraticBezierTo(w * 0.26, h * 0.74, w * 0.18, h * 0.5);
    canvas.drawPath(bowl, Paint()..color = color);

    // Stand & base
    canvas.drawRect(
      Rect.fromLTWH(w * 0.45, h * 0.72, w * 0.1, h * 0.12),
      Paint()..color = color,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.82, w * 0.44, h * 0.09),
        const Radius.circular(3),
      ),
      Paint()..color = _gold,
    );
  }

  void _paintTempleGopuram(Canvas canvas, double w, double h) {
    final gopuram = Paint()..color = color;
    // Kalasam spires
    final kalasPaint = Paint()..color = _gold;
    for (final x in [0.38, 0.5, 0.62]) {
      canvas.drawCircle(Offset(w * x, h * 0.13), w * 0.035, kalasPaint);
    }
    // Tiered gopuram trapezoid
    final body = Path()
      ..moveTo(w * 0.34, h * 0.18)
      ..lineTo(w * 0.66, h * 0.18)
      ..lineTo(w * 0.82, h * 0.86)
      ..lineTo(w * 0.18, h * 0.86)
      ..close();
    canvas.drawPath(body, gopuram);

    // Tier lines
    final linePaint = Paint()
      ..color = const Color(0xFFFFE19C)
      ..strokeWidth = 1.4;
    for (final y in [0.36, 0.52, 0.68]) {
      canvas.drawLine(Offset(w * 0.3, h * y), Offset(w * 0.7, h * y), linePaint);
    }
    // Doorway arch
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.42, h * 0.68, w * 0.16, h * 0.18),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFFE19C),
    );
  }

  void _paintAshokaChakra(Canvas canvas, Offset center, double w) {
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawCircle(center, w * 0.4, ring);
    canvas.drawCircle(center, w * 0.08, Paint()..color = _gold);
    final spoke = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    for (int i = 0; i < 12; i++) {
      final a = (2 * math.pi / 12) * i;
      canvas.drawLine(
        center,
        Offset(
          center.dx + w * 0.38 * math.cos(a),
          center.dy + w * 0.38 * math.sin(a),
        ),
        spoke,
      );
    }
  }

  void _paintGovtBuilding(Canvas canvas, double w, double h) {
    final roof = Path()
      ..moveTo(w * 0.5, h * 0.14)
      ..lineTo(w * 0.88, h * 0.36)
      ..lineTo(w * 0.12, h * 0.36)
      ..close();
    canvas.drawPath(roof, Paint()..color = _gold);
    for (final x in [0.22, 0.44, 0.66]) {
      canvas.drawRect(
        Rect.fromLTWH(w * x, h * 0.4, w * 0.12, h * 0.36),
        Paint()..color = color,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.78, w * 0.76, h * 0.1),
        const Radius.circular(3),
      ),
      Paint()..color = color,
    );
  }

  void _paintCross(Canvas canvas, double w, double h) {
    final paint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.42, h * 0.12, w * 0.16, h * 0.76),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.3, w * 0.56, h * 0.16),
        const Radius.circular(3),
      ),
      paint,
    );
  }

  void _paintCrescentStar(Canvas canvas, Offset center, double w) {
    final moon = Path()
      ..addOval(Rect.fromCircle(center: center, radius: w * 0.38));
    final cut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx + w * 0.15, center.dy - w * 0.06),
          radius: w * 0.31,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, moon, cut),
      Paint()..color = color,
    );
    _drawStar(
      canvas,
      Offset(center.dx + w * 0.22, center.dy - w * 0.12),
      w * 0.14,
      _gold,
      5,
    );
  }

  void _paintDharmaWheel(Canvas canvas, Offset center, double w) {
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawCircle(center, w * 0.38, ring);
    canvas.drawCircle(center, w * 0.1, Paint()..color = _gold);
    final spoke = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    for (int i = 0; i < 8; i++) {
      final a = (2 * math.pi / 8) * i;
      canvas.drawLine(
        center,
        Offset(
          center.dx + w * 0.36 * math.cos(a),
          center.dy + w * 0.36 * math.sin(a),
        ),
        spoke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmblemPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}
