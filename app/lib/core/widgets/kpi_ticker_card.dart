import 'package:flutter/material.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/theme/app_colors.dart';
import 'package:hometown_workforce/core/theme/app_text_styles.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/number_ticker.dart';

/// A dashboard KPI tile: uppercase label, big tabular value, optional delta,
/// and an optional sparkline drawn along the bottom edge.
class KpiTickerCard extends StatelessWidget {
  const KpiTickerCard({
    required this.label,
    required this.value,
    super.key,
    this.delta,
    this.deltaPositive = true,
    this.sparkline,
    this.trailing,
    this.onTap,
  });

  final String label;
  final String value;
  final String? delta;
  final bool deltaPositive;
  final VoidCallback? onTap;

  /// Normalised 0..1 points for the sparkline; null hides it.
  final List<double>? sparkline;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(Sp.s14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.medium),
        border: Border.all(color: context.colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabelText.s(label, uppercase: true),
          const SizedBox(height: Sp.s4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              NumberTicker(
                value,
                style: AppTextStyles.displayNumeric.copyWith(
                  fontSize: 24,
                  color: context.colors.onSurface,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: Sp.s6),
                trailing!,
              ],
            ],
          ),
          if (delta != null) ...[
            const SizedBox(height: 2),
            Text(
              delta!,
              style: context.textStyles.bodySmall?.copyWith(
                color: deltaPositive
                    ? AppColors.success
                    : context.colors.onSurface.withValues(alpha: 0.75),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (sparkline != null && sparkline!.length > 1) ...[
            const SizedBox(height: Sp.s8),
            SizedBox(
              height: 28,
              child: CustomPaint(
                size: const Size(double.infinity, 28),
                painter: _SparklinePainter(
                  points: sparkline!,
                  color: context.portal.accent,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Rd.medium),
        child: card,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.points, required this.color});
  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path();
    final dx = size.width / (points.length - 1);
    for (var i = 0; i < points.length; i++) {
      final x = dx * i;
      final y = size.height - (points[i].clamp(0, 1) * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, line);

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.12));
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.points != points || old.color != color;
}
