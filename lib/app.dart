import 'package:emi_cal/core/theme/app_theme.dart';
import 'package:emi_cal/features/emi_calculator/presentation/emi_calculator_screen.dart';
import 'package:material_ui/material_ui.dart';

class EmiCalculatorApp extends StatelessWidget {
  const EmiCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Credit Samadhaan Loan EMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const EmiCalculatorScreen(),
    );
  }
}
