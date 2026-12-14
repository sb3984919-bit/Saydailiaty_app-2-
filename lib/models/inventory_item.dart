import '../core/ids.dart';
import '../core/text_utils.dart';

enum StockStatus { available, low, out }

/// كيان الصنف الدوائي (InventoryItem) — جدول 3-14 في التحليل.
class InventoryItem {
  const InventoryItem({
    required this.itemId,
    required this.pharmacyId,
    required this.scientificName,
    required this.searchKey,
    this.tradeName,
    required this.formStrength,
    required this.quantity,
    required this.price,
    required this.updatedAt,
  });

  /// صنف جديد: يولّد المعرّف والمفتاح الموحّد ووقت التحديث.
  factory InventoryItem.create({
    required String pharmacyId,
    required String scientificName,
    String? tradeName,
    required String formStrength,
    required int quantity,
    required double price,
  }) {
    return InventoryItem(
      itemId: newId(),
      pharmacyId: pharmacyId,
      scientificName: scientificName.trim(),
      searchKey: normalizeKey(scientificName),
      tradeName: blankToNull(tradeName),
      formStrength: formStrength.trim(),
      quantity: quantity,
      price: price,
      updatedAt: DateTime.now(),
    );
  }

  /// كمية أقل من أو تساوي هذا الحد تُعدّ «كمية قليلة».
  /// (التحليل لا يحدد القيمة، فهي هنا قابلة للتعديل.)
  static const int lowStockThreshold = 5;

  /// للمريض: كمية تبلغ هذا الحد أو تزيد عليه تُعرض «متوفر»،
  /// وما دونها «كمية محدودة» (دون إظهار العدد الفعلي).
  static const int plentyThreshold = 20;

  final String itemId;
  final String pharmacyId;
  final String scientificName;

  /// الاسم العلمي بعد توحيد الصيغة (يُولَّد تلقائياً).
  final String searchKey;
  final String? tradeName;

  /// الشكل الدوائي والتركيز، مثل: أقراص 500 مجم.
  final String formStrength;

  /// الكمية بالعلب؛ الصفر يعني نفاد الصنف.
  final int quantity;

  /// سعر العلبة بالجنيه.
  final double price;
  final DateTime updatedAt;

  /// هل الكمية وفيرة؟ (حالة «متوفر» في شاشة النتائج).
  bool get isPlentiful => quantity >= plentyThreshold;

  StockStatus get status {
    if (quantity <= 0) return StockStatus.out;
    if (quantity <= lowStockThreshold) return StockStatus.low;
    return StockStatus.available;
  }

  /// نسخة معدلة. نص فارغ في [tradeName] يمسح الاسم التجاري،
  /// وتغيير [scientificName] يعيد توليد المفتاح الموحّد.
  InventoryItem copyWith({
    String? scientificName,
    String? tradeName,
    String? formStrength,
    int? quantity,
    double? price,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      itemId: itemId,
      pharmacyId: pharmacyId,
      scientificName: scientificName?.trim() ?? this.scientificName,
      searchKey:
          scientificName != null ? normalizeKey(scientificName) : searchKey,
      tradeName: tradeName != null ? blankToNull(tradeName) : this.tradeName,
      formStrength: formStrength?.trim() ?? this.formStrength,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// هل يطابق الصنف نص البحث؟ كل كلمة في النص يجب أن تظهر في
  /// الاسم العلمي أو التجاري أو الشكل والتركيز، فيطابق مثلاً
  /// «باراسيتامول» و«باراسيتامول 500 مجم».
  bool matchesQuery(String query) {
    final tokens =
        normalizeKey(query).split(' ').where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) return false;
    final haystack = normalizeKey('$searchKey ${tradeName ?? ''} $formStrength');
    return tokens.every((t) => haystack.contains(t));
  }
}
