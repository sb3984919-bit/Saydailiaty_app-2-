import 'package:flutter/material.dart';

import '../models/inventory_item.dart';
import '../models/search_result.dart';
import '../theme/app_colors.dart';

/// بطاقة صيدلية في شاشة النتائج: الاسم والعنوان وحالة التوفر (متوفر / كمية
/// محدودة) دون إظهار السعر أو الكمية، مع زري «اتصال» و«تفاصيل».
class PharmacyResultCard extends StatelessWidget {
  const PharmacyResultCard({
    super.key,
    required this.result,
    required this.onDetails,
    required this.onCall,
  });

  final SearchResult result;
  final VoidCallback onDetails;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final pharmacy = result.pharmacy;
    final item = result.item;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14.5, 9.5, 10.5, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  pharmacy.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
              ),
              AvailabilityBadge(plentiful: item.isPlentiful),
            ],
          ),
          const SizedBox(height: 2.5),
          Text(
            pharmacy.address ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PillButton(label: 'اتصال', filled: false, onPressed: onCall),
                const SizedBox(width: 8),
                _PillButton(label: 'تفاصيل', filled: true, onPressed: onDetails),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// شارة التوفر للمريض في شاشة النتائج: «متوفر» (أخضر) عند كمية وفيرة،
/// و«كمية محدودة» (أصفر) فيما دون ذلك.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({super.key, required this.plentiful});

  final bool plentiful;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 68, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: plentiful ? AppColors.stockAvailable : AppColors.stockLow,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        plentiful ? 'متوفر' : 'كمية محدودة',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
    );
  }
}

/// شارة حالة المخزون للصيدلية: متوفر (أخضر) / كمية قليلة (أصفر) / نافد (أحمر).
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.status, this.compact = false});
  final StockStatus status;

  /// تسميات مختصرة لشاشة المخزون: متوفر / قليل / نفد.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      StockStatus.available => ('متوفر', AppColors.stockAvailable),
      StockStatus.low => (compact ? 'قليل' : 'كمية قليلة', AppColors.stockLow),
      StockStatus.out => (compact ? 'نفد' : 'نافد', AppColors.stockOut),
    };

    return Container(
      constraints: const BoxConstraints(minWidth: 68, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
      ),
    );
  }
}

/// زر كبسولي صغير: مملوء بالأزرق المخضر أو مفرغ بإطار.
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const textStyle =
        TextStyle(fontSize: 15, fontWeight: FontWeight.bold, height: 1.1);
    const size = Size(92, 24);

    if (filled) {
      return ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: size,
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: const StadiumBorder(),
          textStyle: textStyle,
        ),
        child: Text(label),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.teal,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.teal, width: 1.5),
        minimumSize: size,
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const StadiumBorder(),
        textStyle: textStyle,
      ),
      child: Text(label),
    );
  }
}
