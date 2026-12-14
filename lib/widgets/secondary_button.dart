import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// زر أبيض بإطار ونص داكن (مثل «إلغاء»)؛ الإطار فاتح افتراضياً.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.borderColor = AppColors.border,
    this.height = 46,
  });

  final String label;
  final VoidCallback onPressed;
  final Color borderColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.darkButton,
          side: BorderSide(color: borderColor, width: 1.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        child: Text(label),
      ),
    );
  }
}
