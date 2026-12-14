import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// دائرة فاتحة فيها جرس رمادي مشطوب بخط أحمر (رمز «غير متوفر حالياً»).
class BellOffIcon extends StatelessWidget {
  const BellOffIcon({super.key, this.size = 118});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Color(0xFFE9ECF5),
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.notifications,
                size: size * 0.47, color: const Color(0xFFB6BCD2)),
            Positioned.fill(child: CustomPaint(painter: _SlashPainter())),
          ],
        ),
      ),
    );
  }
}

/// الخط الأحمر المائل من أعلى اليسار إلى أسفل اليمين (كما في التصميم).
class _SlashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.badge
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.24, size.height * 0.15),
      Offset(size.width * 0.76, size.height * 0.82),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
