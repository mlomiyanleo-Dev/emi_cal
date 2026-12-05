import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/presentation/loan_field_presentation.dart';
import 'package:material_ui/material_ui.dart';

class LoanRangeSlider extends StatelessWidget {
  const LoanRangeSlider({
    super.key,
    required this.spec,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
  });

  final LoanSliderSpec spec;
  final double value;
  final ValueChanged<double> onChanged;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 3,
            activeTrackColor: AppColors.teal,
            inactiveTrackColor: AppColors.line,
            thumbShape: const _RingThumbShape(),
            overlayColor: AppColors.teal.withValues(alpha: 0.12),
          ),
          child: Semantics(
            label: semanticsLabel,
            child: Slider(
              value: value,
              min: spec.min,
              max: spec.max,
              divisions: spec.divisions,
              onChanged: onChanged,
            ),
          ),
        ),
        Row(
          children: [
            for (final mark in spec.marks)
              Expanded(
                child: Text(
                  mark,
                  textAlign: _markAlignment(spec.marks, mark),
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ),
          ],
        ),
        if (spec.hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              spec.hint!,
              style: const TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ),
      ],
    );
  }

  TextAlign _markAlignment(List<String> marks, String mark) {
    if (mark == marks.first) return TextAlign.left;
    if (mark == marks.last) return TextAlign.right;
    return TextAlign.center;
  }
}

class _RingThumbShape extends SliderComponentShape {
  const _RingThumbShape();

  static const double _radius = 6.5;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    canvas.drawCircle(center, _radius, Paint()..color = AppColors.card);
    canvas.drawCircle(
      center,
      _radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.teal,
    );
  }
}
