import '../core/text_utils.dart';
import '../models/inventory_item.dart';
import '../models/pharmacy.dart';
import 'availability_matcher.dart';
import 'notification_repository.dart';
import 'sample_notification_repository.dart';

/// يطابق الصنف الذي أصبح متوفراً مع طلبات المتابعة المنتظرة، فيحوّل كل طلب
/// مطابق إلى إشعار وارد. في النسخة الحقيقية تقوم Cloud Function بالدور نفسه
/// وترسل الإشعار عبر FCM.
class SampleAvailabilityMatcher implements AvailabilityMatcher {
  SampleAvailabilityMatcher({required this.notifications});

  /// النسخة المشتركة التي يستعملها التطبيق.
  static final SampleAvailabilityMatcher shared =
      SampleAvailabilityMatcher(notifications: SampleNotificationRepository.shared);

  final NotificationRepository notifications;

  @override
  Future<int> onItemSaved({
    required InventoryItem item,
    InventoryItem? previous,
    required Pharmacy pharmacy,
  }) async {
    if (!becameAvailable(item, previous)) return 0;

    final matching = await notifications.pendingMatching(item);
    for (final request in matching) {
      await notifications.markSent(
        request.requestId,
        pharmacyId: pharmacy.pharmacyId,
        title: 'توفر دواء ${item.scientificName}',
        body: 'أصبح متوفراً في ${pharmacy.name} – ${boxesText(item.quantity)}',
      );
    }
    return matching.length;
  }
}
