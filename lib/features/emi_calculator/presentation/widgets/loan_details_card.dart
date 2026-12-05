import 'package:emi_cal/core/formatting/number_formatting.dart';
import 'package:emi_cal/core/localization/app_strings.dart';
import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:emi_cal/core/theme/card_decoration.dart';
import 'package:emi_cal/features/emi_calculator/domain/loan_field.dart';
import 'package:emi_cal/features/emi_calculator/presentation/error_messages.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_event.dart';
import 'package:emi_cal/features/emi_calculator/presentation/bloc/emi_state.dart';
import 'package:emi_cal/features/emi_calculator/presentation/loan_field_presentation.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/loan_input_field.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/loan_range_slider.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/loan_type_tabs.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/numeric_input_formatter.dart';
import 'package:emi_cal/features/emi_calculator/presentation/widgets/tenure_unit_toggle.dart';
import 'package:material_ui/material_ui.dart';

/// The input panel: loan type tabs, the three loan fields and the actions.
class LoanDetailsCard extends StatelessWidget {
  const LoanDetailsCard({
    super.key,
    required this.state,
    required this.onEvent,
  });

  final EmiState state;
  final ValueChanged<EmiEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: CardDecoration.panel,
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardHeader(),
          const SizedBox(height: 12),
          LoanTypeTabs(
            presets: state.presets,
            selected: state.selectedPreset,
            onSelected: (preset) => onEvent(LoanPresetSelected(preset)),
          ),
          const SizedBox(height: 14),
          for (final field in LoanField.values) ...[
            _LoanFieldSection(field: field, state: state, onEvent: onEvent),
            const SizedBox(height: 14),
          ],
          if (state.calculationFailure != null) ...[
            _ErrorNotice(
              message: calculationFailureText(
                context.strings,
                state.calculationFailure!,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _ActionRow(onEvent: onEvent),
        ],
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader();

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.t('card.title'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                strings.t('card.subtitle'),
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const Icon(Icons.tune, size: 16, color: AppColors.muted),
      ],
    );
  }
}

class _LoanFieldSection extends StatelessWidget {
  const _LoanFieldSection({
    required this.field,
    required this.state,
    required this.onEvent,
  });

  final LoanField field;
  final EmiState state;
  final ValueChanged<EmiEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final input = state.input;
    final strings = context.strings;
    final errorCode = state.fieldErrors[field];
    final error = errorCode == null
        ? null
        : loanInputErrorText(strings, errorCode, input.tenureUnit);
    final spec = LoanSliderSpec.forField(field, input.tenureUnit, strings);
    final sliderValue = spec.clamp(
      parseNumber(input.textOf(field)) ?? spec.min,
    );
    final label = field.label(strings, input.tenureUnit);

    final inputField = LoanInputField(
      text: input.textOf(field),
      placeholder: field.placeholder(strings),
      prefixText: field.prefixText,
      suffixText: field.suffixText,
      hasError: error != null,
      inputFormatter: NumericInputFormatter(
        groupThousands: field == LoanField.amount,
      ),
      semanticsLabel: label,
      onChanged: (text) => onEvent(LoanFieldChanged(field, text)),
      onFocusLost: () => onEvent(LoanFieldBlurred(field)),
      onSubmitted: () => onEvent(const CalculateEmiRequested()),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        if (field == LoanField.tenure)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: inputField),
              const SizedBox(width: 8),
              TenureUnitToggle(
                selected: input.tenureUnit,
                onSelected: (unit) => onEvent(TenureUnitChanged(unit)),
              ),
            ],
          )
        else
          inputField,
        if (error != null) ...[
          const SizedBox(height: 6),
          _ErrorNotice(message: error),
        ],
        const SizedBox(height: 10),
        LoanRangeSlider(
          spec: spec,
          value: sliderValue,
          semanticsLabel: strings.t('fields.slider_semantics', {
            'label': label,
          }),
          onChanged: (value) =>
              onEvent(LoanFieldChanged(field, spec.toText(value))),
        ),
      ],
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 14,
            color: AppColors.error,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.onEvent});

  final ValueChanged<EmiEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.teal,
              foregroundColor: AppColors.card,
              minimumSize: const Size(0, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () => onEvent(const CalculateEmiRequested()),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(strings.t('actions.calculate')),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 16),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.line),
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: () => onEvent(const EmiFormReset()),
          child: Text(strings.t('actions.reset')),
        ),
      ],
    );
  }
}
