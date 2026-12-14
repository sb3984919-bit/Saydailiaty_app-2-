import '../models/inventory_item.dart';
import '../models/search_result.dart';

/// خطأ في عمليات المخزون برسالة عربية جاهزة للعرض.
class InventoryException implements Exception {
  const InventoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// مصدر بيانات الأصناف. تُكتب لاحقاً نسخة Firestore بالواجهة نفسها دون تغيير الشاشات.
abstract class InventoryRepository {
  /// الأصناف المتوفرة (الكمية > 0) المطابقة لنص البحث مع صيدلياتها.
  Future<List<SearchResult>> searchAvailable(String query);

  /// كل أصناف صيدلية معينة (بما فيها النافدة) لشاشة المخزون.
  Future<List<InventoryItem>> listByPharmacy(String pharmacyId);

  /// إضافة صنف جديد (UC-12). يرمي [InventoryException] إن وُجد الصنف نفسه
  /// بالتركيز نفسه في مخزون الصيدلية.
  Future<InventoryItem> addItem(InventoryItem item);

  /// تعديل صنف قائم (UC-13) مع تحديث وقت التعديل، ويعيد النسخة المحفوظة.
  Future<InventoryItem> updateItem(InventoryItem item);

  /// حذف صنف من المخزون (UC-14).
  Future<void> deleteItem(String itemId);
}
