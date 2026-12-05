import 'package:emi_cal/core/layout/screen_layout.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_bloc.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_event.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_state.dart';
import 'package:emi_cal/features/emi_calculator/presentation/info_panel.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/calculator_footer.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/calculator_header.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/disclaimer_banner.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/info_panel_dialog.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/loan_details_card.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/repayment_summary_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:emi_cal/core/localization/app_strings.dart';

class EmiCalculatorScreen extends StatelessWidget {
  const EmiCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmiBloc(),
      child: const _EmiCalculatorView(),
    );
  }
}

class _EmiCalculatorView extends StatelessWidget {
  const _EmiCalculatorView();

  static const double _contentMaxWidth = 912;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EmiBloc, EmiState>(
      builder: (context, state) {
        final onEvent = context.read<EmiBloc>().add;

        void openPanel(InfoPanel panel) {
          showDialog<void>(
            context: context,
            builder: (_) =>
                InfoPanelDialog(panel: panel, breakdown: state.breakdown),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final layout = ScreenLayout.fromWidth(constraints.maxWidth);
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CalculatorHeader(onPanelSelected: openPanel),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: layout.horizontalPadding,
                          vertical: 28,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _contentMaxWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _PageTitle(),
                                const SizedBox(height: 28),
                                _CalculatorBody(
                                  state: state,
                                  layout: layout,
                                  onEvent: onEvent,
                                ),
                                const SizedBox(height: 16),
                                const DisclaimerBanner(),
                              ],
                            ),
                          ),
                        ),
                      ),
                      CalculatorFooter(onPanelSelected: openPanel),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.t('page.breadcrumb'),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 0.8,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strings.t('page.title'),
          style: const TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          strings.t('page.subtitle'),
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// Inputs stay in a narrow column until a result exists; once it does, the
/// summary sits beside the form on medium and larger layouts.
class _CalculatorBody extends StatelessWidget {
  const _CalculatorBody({
    required this.state,
    required this.layout,
    required this.onEvent,
  });

  static const double _columnGap = 22;
  static const double _formMaxWidthWithoutResult = 512;

  final EmiState state;
  final ScreenLayout layout;
  final ValueChanged<EmiEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final form = LoanDetailsCard(state: state, onEvent: onEvent);
    final breakdown = state.breakdown;

    if (breakdown == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _formMaxWidthWithoutResult,
          ),
          child: form,
        ),
      );
    }

    final summary = RepaymentSummaryCard(breakdown: breakdown);
    if (layout.showsSideBySideCards) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: form),
          const SizedBox(width: _columnGap),
          Expanded(child: summary),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        form,
        const SizedBox(height: _columnGap),
        summary,
      ],
    );
  }
}
