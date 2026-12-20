import 'package:flutter/material.dart';

/// Geometric KinoMux mark matching tools/make_icon.py (app_icon.ico / .png).
class KinoLogoMark extends StatelessWidget {
  const KinoLogoMark({
    super.key,
    this.size = 20,
    this.accentColor,
  });

  final double size;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? const Color(0xFF4C9AFF);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _KinoLogoPainter(accent: accent),
      ),
    );
  }
}

class _KinoLogoPainter extends CustomPainter {
  _KinoLogoPainter({required this.accent});

  final Color accent;

  static const _bg = Color(0xFF161A23);
  static const _fg = Color(0xFFEEF1F6);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final bgPaint = Paint()..color = _bg;
    final fgPaint = Paint()..color = _fg;
    final accentPaint = Paint()..color = accent;

    final pad = s * 0.04;
    final radius = s * 0.22;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(pad, pad, s - pad, s - pad),
        Radius.circular(radius),
      ),
      bgPaint,
    );

    final stemX0 = s * 0.28;
    final stemX1 = s * 0.39;
    final yTop = s * 0.24;
    final yBot = s * 0.76;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(stemX0, yTop, stemX1, yBot),
        Radius.circular(s * 0.03),
      ),
      fgPaint,
    );

    final midY = s * 0.50;
    final armW = s * 0.11;
    final joinX = stemX1 + s * 0.02;
    final endX = s * 0.65;

    final upperArm = Path()
      ..moveTo(joinX, midY)
      ..lineTo(endX, yTop)
      ..lineTo(endX + armW, yTop)
      ..lineTo(joinX + armW, midY)
      ..close();
    canvas.drawPath(upperArm, accentPaint);

    final lowerArm = Path()
      ..moveTo(joinX, midY)
      ..lineTo(joinX + armW, midY)
      ..lineTo(endX + armW, yBot)
      ..lineTo(endX, yBot)
      ..close();
    canvas.drawPath(lowerArm, fgPaint);
  }

  @override
  bool shouldRepaint(_KinoLogoPainter oldDelegate) =>
      oldDelegate.accent != accent;
}
