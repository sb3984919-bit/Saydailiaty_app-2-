import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شعار التطبيق: دائرة بيضاء بعلامة زائد بالأزرق المخضر.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 60});

  final double size;

  @override
  Widget build(BuildContext context) {
    final long = size * 0.45;
    final thick = size * 0.133;
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: long, height: thick, color: AppColors.teal),
          Container(width: thick, height: long, color: AppColors.teal),
        ],
      ),
    );
  }
}
