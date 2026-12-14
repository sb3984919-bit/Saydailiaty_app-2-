import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// معاينة الخريطة بالشكل الموجود في التصاميم: خلفية خضراء رمادية، شبكة
/// وطريق أبيض ودبوس أحمر.
///
/// - [caption] نص أسفل الخريطة: شارة بيضاء (مثل إحداثيات الموقع المحدد)، أو
///   نص رمادي عادي إذا كان [captionPlain] صحيحاً (مثل «خريطة موقع الصيدلية»).
/// - هذه رسمة ثابتة وليست خريطة تفاعلية.
class MapPreview extends StatelessWidget {
  const MapPreview({
    super.key,
    this.caption,
    this.captionPlain = false,
    this.height = 110,
    this.gridColumns = 5,
    this.gridRows = 0,
    this.pinRadius = 10,
    this.pinX = 0.5,
    this.pinY = 0.32,
  });

  final String? caption;
  final bool captionPlain;
  final double height;
  final int gridColumns;
  final int gridRows;
  final double pinRadius;
  final double pinX;
  final double pinY;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'خريطة موقع الصيدلية',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _MapPainter(
                    gridColumns: gridColumns,
                    gridRows: gridRows,
                    pinRadius: pinRadius,
                    pinX: pinX,
                    pinY: pinY,
                  ),
                ),
              ),
              if (caption != null)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: captionPlain ? 8 : 6),
                    child: captionPlain
                        ? Text(
                            caption!,
                            style: const TextStyle(
                                color: Color(0xFFA3ABAA), fontSize: 11),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(217),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              caption!,
                              style: const TextStyle(
                                  color: AppColors.textDark, fontSize: 11),
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.gridColumns,
    required this.gridRows,
    required this.pinRadius,
    required this.pinX,
    required this.pinY,
  });

  final int gridColumns;
  final int gridRows;
  final double pinRadius;
  final double pinX;
  final double pinY;

  @override
  void paint(Canvas canvas, Size size) {
    // الخلفية.
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFDDE8E4));

    // الشبكة: خطوط عمودية وأفقية تقسم الخريطة إلى خلايا متساوية.
    final grid = Paint()
      ..color = const Color(0xFFD3E0DC)
      ..strokeWidth = 1.5;
    for (var i = 1; i < gridColumns; i++) {
      final x = size.width * i / gridColumns;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var j = 1; j < gridRows; j++) {
      final y = size.height * j / gridRows;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // الطريق الأبيض.
    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(0, size.height * 0.53)
      ..lineTo(size.width * 0.41, size.height * 0.26)
      ..lineTo(size.width * 0.70, size.height * 0.57)
      ..lineTo(size.width, size.height * 0.20);
    canvas.drawPath(path, road);

    // الدبوس: رأس دائري وذيل مثلث ونقطة بيضاء.
    final cx = size.width * pinX;
    final cy = size.height * pinY;
    final r = pinRadius;
    final head = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    final tail = Path()
      ..moveTo(cx - r * 0.85, cy + r * 0.5)
      ..lineTo(cx, cy + r * 2.1)
      ..lineTo(cx + r * 0.85, cy + r * 0.5)
      ..close();
    canvas.drawPath(Path.combine(PathOperation.union, head, tail),
        Paint()..color = AppColors.badge);
    canvas.drawCircle(Offset(cx, cy), r * 0.38, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.gridColumns != gridColumns ||
      old.gridRows != gridRows ||
      old.pinRadius != pinRadius ||
      old.pinX != pinX ||
      old.pinY != pinY;
}
