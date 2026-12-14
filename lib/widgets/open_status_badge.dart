import 'package:flutter/material.dart';

import '../core/working_hours.dart';
import '../theme/app_colors.dart';

/// شارة «مفتوحة الآن» (أخضر) أو «مغلقة الآن» (أحمر). لا تظهر إن كانت الحالة غير معروفة.
class OpenStatusBadge extends StatelessWidget {
  const OpenStatusBadge({super.key, required this.status});

  final OpenStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == OpenStatus.unknown) return const SizedBox.shrink();

    final open = status == OpenStatus.open;
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: open ? AppColors.stockAvailable : AppColors.stockOut,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        open ? 'مفتوحة الآن' : 'مغلقة الآن',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
    );
  }
}
