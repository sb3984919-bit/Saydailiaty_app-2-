import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// شريط عنوان الشاشات الداخلية: كحلي، عنوان أبيض في الوسط (وسطر فرعي اختياري)،
/// وسهم رجوع يظهر يميناً في الواجهة العربية.
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
  });

  final String title;
  final String? subtitle;

  /// أزرار في طرف الشريط المقابل لسهم الرجوع (يساراً في العربية).
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    const titleStyle =
        TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.2);

    return AppBar(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      actions: actions,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      leading: IconButton(
        tooltip: 'رجوع',
        icon: const Icon(Icons.arrow_back_ios_new, size: 22),
        onPressed: () => Navigator.maybePop(context),
      ),
      title: subtitle == null
          ? Text(title, style: titleStyle)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: titleStyle),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: AppColors.subtitle,
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    height: 1.3,
                  ),
                ),
              ],
            ),
    );
  }
}
