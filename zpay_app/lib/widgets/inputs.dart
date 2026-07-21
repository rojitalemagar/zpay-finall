import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.prefixText,
    this.prefixIcon,
    this.validator,
    this.textInputAction,
    this.onChanged,
    this.enabled = true,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? prefixText;
  final IconData? prefixIcon;
  final FormFieldValidator<String>? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      enabled: enabled,
      inputFormatters: inputFormatters,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        labelText: label,
        prefixText: prefixText,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
      validator: validator,
    );
  }
}

/// Real, focusable PIN/OTP entry: renders [length] boxes like the original static
/// prototype but is backed by an actual (invisible) text field so the digits the
/// user types are captured in [controller] instead of being purely decorative.
class PinCodeField extends StatefulWidget {
  const PinCodeField({
    super.key,
    required this.length,
    required this.controller,
    this.autofocus = false,
    this.onCompleted,
    this.errorText,
  });

  final int length;
  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String>? onCompleted;
  final String? errorText;

  @override
  State<PinCodeField> createState() => _PinCodeFieldState();
}

class _PinCodeFieldState extends State<PinCodeField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleChanged);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleChanged);
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleChanged() {
    setState(() {});
    if (widget.controller.text.length == widget.length) {
      widget.onCompleted?.call(widget.controller.text);
    }
  }

  void _handleFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final value = widget.controller.text;
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.length, (index) {
                  final filled = index < value.length;
                  final isActive = index == value.length && _focusNode.hasFocus;
                  return Container(
                    width: 42,
                    height: 48,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.errorText != null
                            ? AppColors.danger
                            : (filled || isActive)
                            ? AppColors.primary
                            : Colors.black.withValues(alpha: 0.14),
                        width: isActive ? 1.6 : 1,
                      ),
                    ),
                    child: Center(
                      child: filled
                          ? const SizedBox(
                              width: 10,
                              height: 10,
                              child: DecoratedBox(decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                            )
                          : null,
                    ),
                  );
                }),
              ),
              // A real, full-size (just visually transparent) field laid over the
              // boxes -- not a 1x1 trick -- so it's a normal tap target for real
              // users and isn't dropped from the semantics tree the way a
              // zero-opacity element can be. InputDecoration.collapsed (not a
              // plain InputDecoration) is required here: a plain one inherits the
              // app theme's filled/bordered/labelled look, which paints an opaque
              // box on top of the dot boxes below and hides them entirely.
              Positioned.fill(
                child: Semantics(
                  label: '${widget.length}-digit code',
                  textField: true,
                  enabled: true,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focusNode,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    showCursor: false,
                    cursorColor: Colors.transparent,
                    style: const TextStyle(color: Colors.transparent),
                    decoration: const InputDecoration.collapsed(hintText: ''),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: 8),
          Text(widget.errorText!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}
