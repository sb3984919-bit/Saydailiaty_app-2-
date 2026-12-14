import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// ترويسة كحلية بحافة سفلية منحنية (أعمق نقطة في المنتصف).
/// [height] هو الارتفاع عند منتصف المنحنى، ويُضاف إليه ارتفاع شريط الحالة.
class CurvedHeader extends StatelessWidget {
  const CurvedHeader({
    super.key,
    required this.height,
    required this.curveDepth,
    required this.child,
  });

  final double height;
  final double curveDepth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return ClipPath(
      clipper: _CurveClipper(curveDepth),
      child: Container(
        color: AppColors.navy,
        width: double.infinity,
        height: height + topInset,
        padding: EdgeInsets.only(top: topInset),
        child: child,
      ),
    );
  }
}

class _CurveClipper extends CustomClipper<Path> {
  const _CurveClipper(this.depth);
  final double depth;

  @override
  Path getClip(Size size) {
    final edge = size.height - depth;
    return Path()
      ..lineTo(0, edge)
      ..quadraticBezierTo(size.width / 2, size.height + depth, size.width, edge)
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant _CurveClipper old) => old.depth != depth;
}
