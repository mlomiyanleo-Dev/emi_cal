import 'package:material_ui/material_ui.dart';
import 'package:emi_cal/core/localization/app_strings.dart';

/// The app logo, shown at its original proportions.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: context.strings.t('semantics.app_logo'),
    );
  }
}
