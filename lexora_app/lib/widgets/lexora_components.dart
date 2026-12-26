import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/lexora_theme.dart';

/// Lexora Concept 2 ("Case file") brand mark from `LogoConcepts.dc.html`:
/// Folded document central support with balanced scales in muted gold (#B89A63)
/// on a rounded navy square (#172B4D), using adaptive stroke weight by size.
class LexoraLogoMark extends StatelessWidget {
  final double size;
  final bool inverted;

  const LexoraLogoMark({
    super.key,
    this.size = 32,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LexoraLogoPainter(inverted: inverted),
    );
  }
}

class _LexoraLogoPainter extends CustomPainter {
  final bool inverted;
  const _LexoraLogoPainter({required this.inverted});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100.0;
    final bgPaint = Paint()
      ..color = inverted ? LexoraColors.gold : LexoraColors.deepBlack;

    // Rounded background rect (22% radius) with crisp burnished-gold border on obsidian black
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(size.width * 0.22),
    );
    canvas.drawRRect(rrect, bgPaint);
    if (!inverted) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = LexoraColors.gold.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, size.width * 0.028),
      );
    }

    // Inner artwork padded nicely (78% of container, centered)
    canvas.save();
    const scale = 0.76;
    final offset = size.width * (1.0 - scale) / 2.0;
    canvas.translate(offset, offset);
    canvas.scale(scale);

    // Adaptive stroke weight matching LogoConcepts.dc.html (crisp at 16px to 180px)
    final double strokeUnits = size.width >= 96
        ? 3.0
        : size.width >= 44
            ? 4.6
            : size.width >= 28
                ? 5.6
                : 7.2;

    final strokePaint = Paint()
      ..color = inverted ? LexoraColors.onGold : LexoraColors.goldBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeUnits * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p = Path()
      // Folded document pillar: M41 16H53L59 22V78H41Z
      ..moveTo(41 * s, 16 * s)
      ..lineTo(53 * s, 16 * s)
      ..lineTo(59 * s, 22 * s)
      ..lineTo(59 * s, 78 * s)
      ..lineTo(41 * s, 78 * s)
      ..close()
      // Folded corner: M53 16V22H59
      ..moveTo(53 * s, 16 * s)
      ..lineTo(53 * s, 22 * s)
      ..lineTo(59 * s, 22 * s)
      // Base & stands: M30 86H70 M41 78V86 M59 78V86
      ..moveTo(30 * s, 86 * s)
      ..lineTo(70 * s, 86 * s)
      ..moveTo(41 * s, 78 * s)
      ..lineTo(41 * s, 86 * s)
      ..moveTo(59 * s, 78 * s)
      ..lineTo(59 * s, 86 * s)
      // Horizontal beams: M12 34H41 M59 34H88
      ..moveTo(12 * s, 34 * s)
      ..lineTo(41 * s, 34 * s)
      ..moveTo(59 * s, 34 * s)
      ..lineTo(88 * s, 34 * s)
      // Left pan triangle strings: M22 34L12 56H32Z
      ..moveTo(22 * s, 34 * s)
      ..lineTo(12 * s, 56 * s)
      ..lineTo(32 * s, 56 * s)
      ..close()
      // Right pan triangle strings: M78 34L68 56H88Z
      ..moveTo(78 * s, 34 * s)
      ..lineTo(68 * s, 56 * s)
      ..lineTo(88 * s, 56 * s)
      ..close()
      // Left pan arc: M12 56A10 10 0 0 0 32 56
      ..moveTo(12 * s, 56 * s)
      ..arcToPoint(
        Offset(32 * s, 56 * s),
        radius: Radius.circular(10 * s),
        clockwise: false,
      )
      // Right pan arc: M68 56A10 10 0 0 0 88 56
      ..moveTo(68 * s, 56 * s)
      ..arcToPoint(
        Offset(88 * s, 56 * s),
        radius: Radius.circular(10 * s),
        clockwise: false,
      );

    canvas.drawPath(p, strokePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LexoraLogoPainter oldDelegate) =>
      oldDelegate.inverted != inverted;
}

class LexoraBrandHeader extends StatelessWidget {
  final double markSize;
  final double fontSize;
  final Widget? trailing;

  const LexoraBrandHeader({
    super.key,
    this.markSize = 32,
    this.fontSize = 18,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LexoraLogoMark(size: markSize),
        const SizedBox(width: 10),
        Text(
          'LEXORA',
          style: GoogleFonts.plusJakartaSans(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: fontSize * 0.22,
            color: LexoraColors.goldBright,
            height: 1.1,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class StatusDotLabel extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;

  const StatusDotLabel({
    super.key,
    required this.label,
    required this.color,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : Colors.transparent,
            border: Border.all(color: color, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class LexoraSurfaceBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final double radius;

  const LexoraSurfaceBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color = LexoraColors.surface,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: color == LexoraColors.surface
              ? LexoraColors.border.withValues(alpha: 0.7)
              : Colors.transparent,
        ),
        boxShadow: [
          BoxShadow(
            color: LexoraColors.obsidian.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

class LexoraFeedbackBanner extends StatelessWidget {
  final String message;
  final Color color;
  final Color background;
  final IconData icon;

  const LexoraFeedbackBanner({
    super.key,
    required this.message,
    required this.color,
    required this.background,
    required this.icon,
  });

  factory LexoraFeedbackBanner.info(String msg) => LexoraFeedbackBanner(
        message: msg,
        color: LexoraColors.navyLight,
        background: LexoraColors.goldSoft,
        icon: Icons.info_outline,
      );

  factory LexoraFeedbackBanner.warning(String msg) => LexoraFeedbackBanner(
        message: msg,
        color: LexoraColors.warning,
        background: LexoraColors.warningSoft,
        icon: Icons.warning_amber_rounded,
      );

  factory LexoraFeedbackBanner.error(String msg) => LexoraFeedbackBanner(
        message: msg,
        color: LexoraColors.danger,
        background: LexoraColors.dangerSoft,
        icon: Icons.error_outline,
      );

  factory LexoraFeedbackBanner.success(String msg) => LexoraFeedbackBanner(
        message: msg,
        color: LexoraColors.success,
        background: LexoraColors.successSoft,
        icon: Icons.check_circle_outline,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(fontSize: 12.5, color: color, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
