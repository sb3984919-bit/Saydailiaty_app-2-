import '../models/inventory_item.dart';
import '../models/pharmacy.dart';

/// هل أصبح الصنف متوفراً الآن؟ أي انتقلت كميته من «لا شيء/صفر» إلى أكثر من صفر.
bool becameAvailable(InventoryItem item, InventoryItem? previous) =>
    item.quantity > 0 && (previous == null || previous.quantity <= 0);

/// مطابقة طلبات المتابعة المنتظرة مع صنف تغيّر مخزونه (إطلاق الإشعارات).
/// تُستدعى بعد كل حفظ في شاشة الدواء، والمنفِّذ يرسل الإشعار فقط عندما
/// [becameAvailable] صحيحة، ويعيد عدد الطلبات التي أُشعرت.
/// التنفيذ الفعلي يُبنى مع شاشتي «الدواء غير متوفر» و«الإشعارات».
abstract class AvailabilityMatcher {
  Future<int> onItemSaved({
    required InventoryItem item,
    InventoryItem? previous,
    required Pharmacy pharmacy,
  });
}

/// تنفيذ مؤقت لا يفعل شيئاً إلى أن تُبنى شاشات الإشعارات.
class NoopAvailabilityMatcher implements AvailabilityMatcher {
  const NoopAvailabilityMatcher();

  @override
  Future<int> onItemSaved({
    required InventoryItem item,
    InventoryItem? previous,
    required Pharmacy pharmacy,
  }) async =>
      0;
}
