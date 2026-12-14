import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../core/text_utils.dart';
import '../data/auth_service.dart';
import '../data/inventory_repository.dart';
import '../data/pharmacy_repository.dart';
import '../models/inventory_item.dart';
import '../models/item_form_args.dart';
import '../models/pharmacy.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/page_app_bar.dart';
import '../widgets/pharmacy_result_card.dart';
import '../widgets/pill_search_field.dart';
import '../services.dart';

/// الشاشة 9 — مخزون الصيدلية المسجلة: عرض الأصناف وإدارتها.
/// - «+» ← شاشة إضافة دواء.
/// - أيقونة التعديل ← شاشة التعديل بالبيانات الحالية.
/// - أيقونة الحذف ← رسالة تأكيد ثم الحذف.
/// - أيقونة المتجر في الشريط ← تعديل بيانات الصيدلية.
class InventoryScreen extends StatefulWidget {
  InventoryScreen({
    super.key,
    required this.pharmacyId,
    InventoryRepository? inventory,
    PharmacyRepository? pharmacies,
  })  : inventory = inventory ?? Services.inventory,
        pharmacies = pharmacies ?? Services.pharmacies;

  final String pharmacyId;
  final InventoryRepository inventory;
  final PharmacyRepository pharmacies;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _search = TextEditingController();

  Pharmacy? _pharmacy;
  List<InventoryItem>? _items; // null أثناء التحميل
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final pharmacy = await widget.pharmacies.getPharmacy(widget.pharmacyId);
      final items = await widget.inventory.listByPharmacy(widget.pharmacyId);
      if (!mounted) return;
      setState(() {
        _pharmacy = pharmacy;
        _items = items;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() {
      _items = null;
      _failed = false;
    });
    _load();
  }

  /// يفتح شاشة ثم يعيد تحميل المخزون عند الرجوع منها.
  Future<void> _open(String route, Object arguments) async {
    await Navigator.pushNamed(context, route, arguments: arguments);
    if (mounted) _load();
  }

  void _add() => _open(
        AppRoutes.itemForm,
        ItemFormArgs(pharmacyId: widget.pharmacyId),
      );

  void _edit(InventoryItem item) => _open(
        AppRoutes.itemForm,
        ItemFormArgs(pharmacyId: widget.pharmacyId, item: item),
      );

  void _editPharmacy() => _open(
        AppRoutes.profileSetup,
        AuthResult(pharmacyId: widget.pharmacyId, profileComplete: true),
      );

  Future<void> _delete(InventoryItem item) async {
    final ok = await confirmDialog(
      context,
      title: 'حذف الصنف',
      message: 'هل تريد حذف «${_label(item)}» من مخزونك؟',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await widget.inventory.deleteItem(item.itemId);
      if (!mounted) return;
      showAppSnackBar(context, 'تم حذف الصنف');
      _load();
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'تعذر حذف الصنف، حاول مرة أخرى');
    }
  }

  static String _label(InventoryItem item) =>
      '${item.scientificName} ${item.formStrength}';

  List<InventoryItem> get _visible {
    final items = _items ?? const <InventoryItem>[];
    if (_search.text.trim().isEmpty) return items;
    return items.where((i) => i.matchesQuery(_search.text)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PageAppBar(
        title: 'مخزون الصيدلية',
        subtitle: _pharmacy?.name,
        actions: [
          IconButton(
            tooltip: 'بيانات الصيدلية',
            icon: const Icon(Icons.storefront, size: 24),
            onPressed: _editPharmacy,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'إضافة صنف جديد',
        onPressed: _add,
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
      body: Stack(
        children: [
          _buildBody(),
          // تلميح بجانب زر الإضافة، كما في التصميم.
          PositionedDirectional(
            end: null,
            start: 19,
            bottom: 36 + MediaQuery.of(context).padding.bottom,
            child: const IgnorePointer(
              child: Text(
                'إضافة صنف جديد ←',
                style: TextStyle(
                    color: AppColors.textMuted, fontSize: 12, height: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_failed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('تعذر تحميل المخزون',
                style: TextStyle(color: AppColors.stockOut)),
            TextButton(onPressed: _retry, child: const Text('إعادة المحاولة')),
          ],
        ),
      );
    }
    final all = _items;
    if (all == null) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.teal));
    }

    final visible = _visible;
    final outCount = all.where((i) => i.status == StockStatus.out).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 13.8, 16, 110),
      children: [
        PillSearchField(
          controller: _search,
          hint: 'ابحث في المخزون',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'إجمالي الأصناف',
                value: all.length,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _StatCard(
                label: 'نفدت كميتها',
                value: outCount,
                color: AppColors.stockOut,
              ),
            ),
          ],
        ),
        const SizedBox(height: 17),
        if (visible.isEmpty)
          _EmptyState(searching: _search.text.trim().isNotEmpty),
        for (var i = 0; i < visible.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == visible.length - 1 ? 0 : 10),
            child: _ItemCard(
              item: visible[i],
              onEdit: () => _edit(visible[i]),
              onDelete: () => _delete(visible[i]),
            ),
          ),
      ],
    );
  }
}

/// بطاقة إحصاء ملونة: عنوان صغير فوق رقم كبير.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 5, 12, 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
                color: Colors.white, fontSize: 12, height: 1.3),
          ),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.searching});
  final bool searching;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(searching ? Icons.search_off : Icons.inventory_2_outlined,
              size: 48, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            searching
                ? 'لا توجد أصناف مطابقة'
                : 'لا توجد أصناف في مخزونك بعد\nاضغط «+» لإضافة أول صنف',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, height: 1.6),
          ),
        ],
      ),
    );
  }
}

/// بطاقة صنف: الاسم والكمية والسعر والحالة، مع أيقونتي الحذف والتعديل.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final InventoryItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14.5, 11, 13.5, 3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${item.scientificName} ${item.formStrength}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 7.5),
                Text(
                  'الكمية: ${item.quantity}   •   السعر: ${formatNumber(item.price)} جنيه',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13, height: 1.2),
                ),
                const SizedBox(height: 1),
                StockBadge(status: item.status, compact: true),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _CircleIconButton(
            tooltip: 'حذف',
            icon: Icons.delete,
            iconColor: AppColors.stockOut,
            background: const Color(0xFFFBE9E9),
            onPressed: onDelete,
          ),
          const SizedBox(width: 12),
          _CircleIconButton(
            tooltip: 'تعديل',
            icon: Icons.edit,
            iconColor: AppColors.teal,
            background: AppColors.tealSoft,
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final Color background;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 19, color: iconColor),
          ),
        ),
      ),
    );
  }
}
