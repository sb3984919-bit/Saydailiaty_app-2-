import 'package:flutter/material.dart';

import '../core/maps_launcher.dart';
import '../core/phone_launcher.dart';
import '../core/text_utils.dart';
import '../core/working_hours.dart';
import '../models/inventory_item.dart';
import '../models/search_result.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/info_card.dart';
import '../widgets/map_preview.dart';
import '../widgets/open_status_badge.dart';
import '../widgets/page_app_bar.dart';

/// الشاشة 3 — تفاصيل الصيدلية المختارة من نتائج البحث.
/// - «اتصال بالصيدلية» ← تطبيق الاتصال.
/// - «عرض الاتجاهات» ← تطبيق خرائط Google على الهاتف للتوجيه إلى الصيدلية.
/// - الرجوع ← شاشة النتائج.
class PharmacyDetailsScreen extends StatelessWidget {
  PharmacyDetailsScreen({
    super.key,
    required this.result,
    PhoneCaller? onCall,
    DirectionsOpener? onDirections,
    DateTime Function()? now,
  })  : onCall = onCall ?? callPhone,
        onDirections = onDirections ?? openDirections,
        now = now ?? DateTime.now;

  final SearchResult result;
  final PhoneCaller onCall;
  final DirectionsOpener onDirections;

  /// الوقت الحالي (قابل للحقن في الاختبارات لحساب حالة العمل).
  final DateTime Function() now;

  void _directions(BuildContext context) {
    final p = result.pharmacy;
    final lat = p.latitude;
    final lng = p.longitude;
    if (lat == null || lng == null) {
      showAppSnackBar(context, 'موقع الصيدلية غير متوفر');
      return;
    }
    onDirections(context, latitude: lat, longitude: lng, label: p.name);
  }

  @override
  Widget build(BuildContext context) {
    final pharmacy = result.pharmacy;
    final item = result.item;
    final status = openStatusAt(pharmacy.workingHours, now());
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PageAppBar(title: 'تفاصيل الصيدلية'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14.8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const MapPreview(
                          height: 189,
                          gridColumns: 6,
                          gridRows: 4,
                          pinRadius: 14,
                          pinX: 0.466,
                          pinY: 0.385,
                          caption: 'خريطة موقع الصيدلية',
                          captionPlain: true,
                        ),
                        const SizedBox(height: 14.8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                pharmacy.name,
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            OpenStatusBadge(status: status),
                          ],
                        ),
                        const SizedBox(height: 24.7),
                        InfoCard(
                          icon: Icons.location_on,
                          label: 'الموقع',
                          value: pharmacy.address ?? 'غير محدد',
                        ),
                        const SizedBox(height: 10.3),
                        InfoCard(
                          icon: Icons.smartphone,
                          label: 'رقم الهاتف',
                          value: pharmacy.phone,
                        ),
                        const SizedBox(height: 10.3),
                        InfoCard(
                          icon: Icons.access_time,
                          label: 'ساعات العمل',
                          value: pharmacy.workingHours ?? 'غير محددة',
                        ),
                        const SizedBox(height: 17.4),
                        _MedicineCard(item: item),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // شريط الأزرار ثابت أسفل الشاشة.
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 22 + bottomInset),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: 'اتصال بالصيدلية',
                        color: AppColors.teal,
                        onPressed: () => onCall(context, pharmacy.phone),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionButton(
                        label: 'عرض الاتجاهات',
                        color: AppColors.darkButton,
                        onPressed: () => _directions(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة الدواء المطلوب مع شارة الكمية والسعر.
class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.item});
  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.status == StockStatus.low
        ? AppColors.stockLow
        : AppColors.stockAvailable;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 10.5, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'الدواء المطلوب',
            style: TextStyle(
                color: AppColors.textMuted, fontSize: 11, height: 1.3),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.scientificName} ${item.formStrength}',
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minHeight: 22),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  '${boxesText(item.quantity)} • ${formatNumber(item.price)} جنيه',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
