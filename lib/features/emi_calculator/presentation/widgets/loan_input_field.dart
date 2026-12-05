import 'package:emi_cal/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Text input whose value is owned by the BLoC. The controller only exists to
/// keep the caret and text in sync with the state when it changes externally.
class LoanInputField extends StatefulWidget {
  const LoanInputField({
    super.key,
    required this.text,
    required this.placeholder,
    required this.hasError,
    required this.inputFormatter,
    required this.onChanged,
    required this.onFocusLost,
    required this.onSubmitted,
    this.prefixText,
    this.suffixText,
    this.semanticsLabel,
  });

  final String text;
  final String placeholder;
  final bool hasError;
  final TextInputFormatter inputFormatter;
  final ValueChanged<String> onChanged;
  final VoidCallback onFocusLost;
  final VoidCallback onSubmitted;
  final String? prefixText;
  final String? suffixText;
  final String? semanticsLabel;

  @override
  State<LoanInputField> createState() => _LoanInputFieldState();
}

class _LoanInputFieldState extends State<LoanInputField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant LoanInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) widget.onFocusLost();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError
        ? AppColors.error
        : AppColors.fieldBorder;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(
        color: borderColor,
        width: widget.hasError ? 1.5 : 1,
      ),
    );

    return Semantics(
      label: widget.semanticsLabel,
      textField: true,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [widget.inputFormatter],
        onChanged: widget.onChanged,
        onSubmitted: (_) => widget.onSubmitted(),
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: widget.placeholder,
          hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
          isDense: true,
          filled: true,
          fillColor: widget.hasError ? AppColors.errorSurface : AppColors.card,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          prefixIcon: widget.prefixText == null
              ? null
              : _Adornment(text: widget.prefixText!, isLeading: true),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          suffixIcon: widget.suffixText == null
              ? null
              : _Adornment(text: widget.suffixText!, isLeading: false),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: AppColors.teal, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class _Adornment extends StatelessWidget {
  const _Adornment({required this.text, required this.isLeading});

  final String text;
  final bool isLeading;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: AppColors.line);
    return Container(
      width: 32,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.page,
        border: Border(
          right: isLeading ? side : BorderSide.none,
          left: isLeading ? BorderSide.none : side,
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: AppColors.muted),
      ),
    );
  }
}
