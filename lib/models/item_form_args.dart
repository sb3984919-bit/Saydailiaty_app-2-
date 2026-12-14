import 'inventory_item.dart';

/// وسائط شاشة إضافة / تعديل الدواء: [item] فارغ للإضافة، ومعبأ للتعديل.
class ItemFormArgs {
  const ItemFormArgs({required this.pharmacyId, this.item});

  final String pharmacyId;
  final InventoryItem? item;

  bool get isEditing => item != null;
}
