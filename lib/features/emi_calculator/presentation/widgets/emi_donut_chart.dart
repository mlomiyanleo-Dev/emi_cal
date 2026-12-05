import 'dart:math';

import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/domain/emi_breakdown.dart';
import 'package:material_ui/material_ui.dart';

/// Donut showing the principal share of the total payment. The principal arc
/// animates to its new share whenever the breakdown changes.
class EmiDonutChart extends StatelessWidget {
  const EmiDonutChart({super.key, required this.breakdown});

  static const double _size = 144;

  final EmiBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Principal ${breakdown.principalShare.toStringAsFixed(1)} percent, '
          'interest ${breakdown.interestShare.toStringAsFixed(1)} percent',
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: breakdown.principalShare / 100),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, share, _) => CustomPaint(
                size: const Size.square(_size),
                painter: _DonutPainter(principalFraction: share),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total Payment',
                    style: TextStyle(fontSize: 9, color: AppColors.muted),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatRupees(breakdown.totalPayment),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.principalFraction});

  /// Proportions taken from the 144-unit design grid.
  static const double _strokeRatio = 23 / 144;
  static const double _radiusRatio = 59 / 144;

  final double principalFraction;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final strokeWidth = side * _strokeRatio;
    final radius = side * _radiusRatio;
    final center = size.center(Offset.zero);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = AppColors.interest,
    );

    if (principalFraction <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * principalFraction,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = AppColors.navy,
    );
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.principalFraction != principalFraction;
}
