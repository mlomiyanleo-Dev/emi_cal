import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class DisclaimerBanner extends StatelessWidget {
  const DisclaimerBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.noticeSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.noticeBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 14,
            color: AppColors.noticeText,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Please note: EMI is an estimate. Actual amounts may vary based on lender terms, '
              'fees and charges. Credit Samadhaan provides loan advisory and debt resolution services.',
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.noticeText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
