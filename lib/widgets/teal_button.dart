import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// زر ثانوي بالأزرق المخضر بعرض كامل (مثل «تحديد موقعي الحالي»).
/// أثناء [busy] يعرض مؤشر تحميل ويبقى بلونه.
class TealButton extends StatelessWidget {
  const TealButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
    this.height = 40,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  /// أيقونة اختيارية تظهر في بداية الزر (يميناً في العربية).
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: busy ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.teal,
          disabledForegroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        child: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
            : icon == null
                ? Text(label)
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 30),
                          child: Icon(icon, size: 18),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 18),
                        child: Text(label),
                      ),
                    ],
                  ),
      ),
    );
  }
}
