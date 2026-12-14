import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// حقل بحث كبسولي (أيقونة بحث زرقاء مخضرة في البداية) مع إطار فاتح.
class PillSearchField extends StatelessWidget {
  const PillSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: AppColors.border, width: 1.5),
    );

    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: AppColors.textDark, fontSize: 15),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: Colors.white,
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
          prefixIcon: const Padding(
            padding: EdgeInsetsDirectional.only(start: 12, end: 8),
            child: Icon(Icons.search, size: 24, color: AppColors.teal),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: AppColors.teal, width: 2),
          ),
        ),
      ),
    );
  }
}
