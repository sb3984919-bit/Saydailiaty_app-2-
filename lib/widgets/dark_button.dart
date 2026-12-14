import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// الزر العريض (تسجيل الدخول، إنشاء الحساب...) بلون داكن افتراضياً، ويمكن
/// تغيير لونه بـ [color]. أثناء [busy] يعرض مؤشر تحميل ويبقى بلونه.
class DarkButton extends StatelessWidget {
  const DarkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.color = AppColors.darkButton,
  });

  final String label;
  final VoidCallback onPressed;
  final bool busy;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}
