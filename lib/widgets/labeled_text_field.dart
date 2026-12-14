import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// حقل إدخال بعنوان صغير فوقه، بتصميم الشاشات (حدود فاتحة وزوايا مدورة).
/// [icon] يظهر في بداية الحقل (يميناً في العربية) و[suffix] في نهايته.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.fieldKey,
    this.focusNode,
    this.hint,
    this.icon,
    this.iconColor = AppColors.fieldIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.validator,
    this.onChanged,
    this.maxLength,
    this.inputFormatters,
    this.autofillHints,
  });

  final String label;
  final TextEditingController controller;
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final FocusNode? focusNode;
  final String? hint;
  final IconData? icon;
  final Color iconColor;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final VoidCallback? onSubmitted;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;

  static OutlineInputBorder _border(Color color, [double width = 1.5]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              color: AppColors.textMuted, fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 3.5),
        TextFormField(
          key: fieldKey,
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          validator: validator,
          onChanged: onChanged,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          autofillHints: autofillHints,
          style: const TextStyle(color: AppColors.textDark, fontSize: 16),
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.hint, fontSize: 15),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 11.5),
            prefixIcon: icon == null
                ? null
                : Padding(
                    padding:
                        const EdgeInsetsDirectional.only(start: 12, end: 8),
                    child: Icon(icon, size: 22, color: iconColor),
                  ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            suffixIcon: suffix,
            suffixIconConstraints: const BoxConstraints(minWidth: 0),
            border: _border(AppColors.border),
            enabledBorder: _border(AppColors.border),
            focusedBorder: _border(AppColors.teal, 2),
            errorBorder: _border(AppColors.stockOut),
            focusedErrorBorder: _border(AppColors.stockOut, 2),
            errorStyle: const TextStyle(fontSize: 12, height: 1.2),
          ),
        ),
      ],
    );
  }
}
