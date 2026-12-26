import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/lexora_theme.dart';

/// Delicate, ultra-subtle repeating background of tiny minimalist law icons:
/// scales of justice, gavel, courthouse pillar, legal scroll, shield, folded file,
/// and classic section mark (§). Opacity is intentionally very soft so content
/// stays razor-sharp and editorial.
class LawWatermarkBackground extends StatelessWidget {
  final Widget child;
  final Color iconColor;
  final double opacity;

  const LawWatermarkBackground({
    super.key,
    required this.child,
    this.iconColor = LexoraColors.gold,
    this.opacity = 0.055,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LawMotifPainter(
                color: iconColor.withValues(alpha: opacity),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _LawMotifPainter extends CustomPainter {
  final Color color;
  const _LawMotifPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    const cellW = 104.0;
    const cellH = 104.0;
    final cols = (size.width / cellW).ceil() + 1;
    final rows = (size.height / cellH).ceil() + 1;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final offsetX = (r.isOdd ? cellW * 0.48 : 0.0) + c * cellW + 18;
        final offsetY = r * cellH + 18;
        final idx = (r * 3 + c * 5) % 7;
        final angle = ((r * 7 + c * 11) % 5 - 2) * 0.09;

        canvas.save();
        canvas.translate(offsetX, offsetY);
        canvas.rotate(angle);
        const s = 0.24; // tiny minute elements (~24px)

        switch (idx) {
          case 0:
            _drawMiniScales(canvas, paint, s);
            break;
          case 1:
            _drawMiniGavel(canvas, paint, s);
            break;
          case 2:
            _drawMiniPillar(canvas, paint, s);
            break;
          case 3:
            _drawMiniScroll(canvas, paint, s);
            break;
          case 4:
            _drawMiniShield(canvas, paint, s);
            break;
          case 5:
            _drawMiniSectionSymbol(canvas, textPainter, color);
            break;
          case 6:
            _drawMiniFile(canvas, paint, s);
            break;
        }
        canvas.restore();
      }
    }
  }

  void _drawMiniScales(Canvas canvas, Paint p, double s) {
    final path = Path()
      ..moveTo(0, -34 * s)
      ..lineTo(0, 32 * s)
      ..moveTo(-22 * s, 32 * s)
      ..lineTo(22 * s, 32 * s)
      ..moveTo(-36 * s, -22 * s)
      ..lineTo(36 * s, -22 * s)
      ..moveTo(-28 * s, -22 * s)
      ..lineTo(-42 * s, 8 * s)
      ..lineTo(-14 * s, 8 * s)
      ..close()
      ..moveTo(28 * s, -22 * s)
      ..lineTo(14 * s, 8 * s)
      ..lineTo(42 * s, 8 * s)
      ..close();
    canvas.drawPath(path, p);
  }

  void _drawMiniGavel(Canvas canvas, Paint p, double s) {
    canvas.save();
    canvas.rotate(-math.pi / 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -14 * s), width: 46 * s, height: 18 * s),
        Radius.circular(4 * s),
      ),
      p,
    );
    canvas.drawLine(Offset(0, -5 * s), Offset(0, 36 * s), p);
    canvas.restore();
    canvas.drawLine(Offset(-28 * s, 34 * s), Offset(28 * s, 34 * s), p);
  }

  void _drawMiniPillar(Canvas canvas, Paint p, double s) {
    final path = Path()
      ..moveTo(-34 * s, -22 * s)
      ..lineTo(0, -38 * s)
      ..lineTo(34 * s, -22 * s)
      ..close()
      ..moveTo(-26 * s, -22 * s)
      ..lineTo(-26 * s, 26 * s)
      ..moveTo(0, -22 * s)
      ..lineTo(0, 26 * s)
      ..moveTo(26 * s, -22 * s)
      ..lineTo(26 * s, 26 * s)
      ..moveTo(-36 * s, 28 * s)
      ..lineTo(36 * s, 28 * s);
    canvas.drawPath(path, p);
  }

  void _drawMiniScroll(Canvas canvas, Paint p, double s) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 44 * s, height: 58 * s),
        Radius.circular(6 * s),
      ),
      p,
    );
    canvas.drawLine(Offset(-12 * s, -12 * s), Offset(12 * s, -12 * s), p);
    canvas.drawLine(Offset(-12 * s, 2 * s), Offset(12 * s, 2 * s), p);
    canvas.drawLine(Offset(-12 * s, 16 * s), Offset(6 * s, 16 * s), p);
  }

  void _drawMiniShield(Canvas canvas, Paint p, double s) {
    final path = Path()
      ..moveTo(0, -36 * s)
      ..lineTo(30 * s, -24 * s)
      ..lineTo(26 * s, 8 * s)
      ..quadraticBezierTo(16 * s, 28 * s, 0, 38 * s)
      ..quadraticBezierTo(-16 * s, 28 * s, -26 * s, 8 * s)
      ..lineTo(-30 * s, -24 * s)
      ..close();
    canvas.drawPath(path, p);
  }

  void _drawMiniFile(Canvas canvas, Paint p, double s) {
    final path = Path()
      ..moveTo(-22 * s, -32 * s)
      ..lineTo(10 * s, -32 * s)
      ..lineTo(24 * s, -18 * s)
      ..lineTo(24 * s, 32 * s)
      ..lineTo(-22 * s, 32 * s)
      ..close()
      ..moveTo(10 * s, -32 * s)
      ..lineTo(10 * s, -18 * s)
      ..lineTo(24 * s, -18 * s);
    canvas.drawPath(path, p);
  }

  void _drawMiniSectionSymbol(Canvas canvas, TextPainter tp, Color color) {
    tp.text = TextSpan(
      text: '§',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        fontFamily: 'serif',
        color: color,
      ),
    );
    tp.layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _LawMotifPainter oldDelegate) =>
      oldDelegate.color != color;
}
