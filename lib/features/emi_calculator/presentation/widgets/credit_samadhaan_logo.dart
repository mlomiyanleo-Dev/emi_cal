import 'package:material_ui/material_ui.dart';

/// The official Credit Samadhaan logo, shown at its original proportions.
class CreditSamadhaanLogo extends StatelessWidget {
  const CreditSamadhaanLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Credit Samadhaan logo',
    );
  }
}
