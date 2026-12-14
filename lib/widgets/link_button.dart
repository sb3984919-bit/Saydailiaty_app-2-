import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// رابط نصي، بالأزرق المخضر افتراضياً.
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.teal,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, height: 1.3),
      ),
      child: Text(label),
    );
  }
}
