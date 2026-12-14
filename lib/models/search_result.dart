import 'inventory_item.dart';
import 'pharmacy.dart';

/// نتيجة بحث: الصنف مع الصيدلية التي يتوفر لديها.
class SearchResult {
  const SearchResult({required this.item, required this.pharmacy});

  final InventoryItem item;
  final Pharmacy pharmacy;
}
