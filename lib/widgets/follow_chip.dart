import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شريحة دواء قيد المتابعة، وبجانبها «×» لإلغاء المتابعة.
class FollowChip extends StatelessWidget {
  const FollowChip({super.key, required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 35),
      padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
      decoration: BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.teal, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.tealText,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          const SizedBox(width: 4),
          Semantics(
            button: true,
            label: 'إلغاء متابعة $label',
            child: InkResponse(
              onTap: onRemove,
              radius: 18,
              child: const Padding(
                padding: EdgeInsets.all(5),
                child: Icon(Icons.close, size: 16, color: AppColors.tealText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
