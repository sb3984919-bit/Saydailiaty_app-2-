import 'package:flutter/material.dart';

import '../core/text_utils.dart';
import '../core/validators.dart';
import '../data/availability_matcher.dart';
import '../data/inventory_repository.dart';
import '../data/medicine_catalog.dart';
import '../data/pharmacy_repository.dart';
import '../models/inventory_item.dart';
import '../models/item_form_args.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/dark_button.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/link_button.dart';
import '../widgets/page_app_bar.dart';
import '../widgets/secondary_button.dart';
import '../services.dart';

/// الشاشة 10 — إضافة دواء أو تعديل دواء قائم.
/// - «حفظ» ← تحقق ثم حفظ ثم عودة للمخزون مع إطلاق مطابقة الإشعارات.
/// - «إلغاء» ← عودة دون حفظ.
/// - «حذف الدواء» (وضع التعديل فقط) ← رسالة تأكيد ثم حذف.
/// تعيد true عند الرجوع إن تغيّر المخزون، وشاشة المخزون تُحدّث نفسها عند الرجوع.
class ItemFormScreen extends StatefulWidget {
  ItemFormScreen({
    super.key,
    required this.args,
    InventoryRepository? inventory,
    PharmacyRepository? pharmacies,
    MedicineCatalog? catalog,
    AvailabilityMatcher? matcher,
  })  : inventory = inventory ?? Services.inventory,
        pharmacies = pharmacies ?? Services.pharmacies,
        catalog = catalog ?? const SampleMedicineCatalog(),
        matcher = matcher ?? Services.matcher;

  final ItemFormArgs args;
  final InventoryRepository inventory;
  final PharmacyRepository pharmacies;
  final MedicineCatalog catalog;
  final AvailabilityMatcher matcher;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _form = GlobalKey<FormState>();
  final _scientific = TextEditingController();
  final _trade = TextEditingController();
  final _strength = TextEditingController();
  final _quantity = TextEditingController();
  final _price = TextEditingController();
  final _scientificFocus = FocusNode();

  List<String> _suggestions = const [];
  int _suggestSeq = 0;
  bool _busy = false;

  InventoryItem? get _existing => widget.args.item;
  bool get _isEdit => widget.args.isEditing;

  @override
  void initState() {
    super.initState();
    final item = _existing;
    if (item != null) {
      _scientific.text = item.scientificName;
      _trade.text = item.tradeName ?? '';
      _strength.text = item.formStrength;
      _quantity.text = '${item.quantity}';
      _price.text = formatNumber(item.price);
    }
    _scientificFocus.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _scientificFocus.removeListener(_onFocusChange);
    _scientificFocus.dispose();
    for (final c in [_scientific, _trade, _strength, _quantity, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  // تختفي الاقتراحات عندما ينتقل المستخدم إلى حقل آخر.
  void _onFocusChange() {
    if (!_scientificFocus.hasFocus && _suggestions.isNotEmpty) {
      setState(() => _suggestions = const []);
    }
  }

  Future<void> _onScientificChanged(String text) async {
    final seq = ++_suggestSeq;
    final list = await widget.catalog.suggest(text);
    if (!mounted || seq != _suggestSeq) return; // وصل رد أحدث، نتجاهل هذا
    setState(() => _suggestions = list);
  }

  void _pickSuggestion(String name) {
    _suggestSeq++; // يلغي أي اقتراحات قيد الجلب
    _scientific.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    setState(() => _suggestions = const []);
  }

  Future<void> _save() async {
    if (_busy) return;
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);

    try {
      final quantity = Validators.parseInt(_quantity.text)!;
      final price = Validators.parseNumber(_price.text)!;

      final InventoryItem saved;
      if (_isEdit) {
        saved = await widget.inventory.updateItem(_existing!.copyWith(
          scientificName: _scientific.text,
          tradeName: _trade.text,
          formStrength: _strength.text,
          quantity: quantity,
          price: price,
        ));
      } else {
        saved = await widget.inventory.addItem(InventoryItem.create(
          pharmacyId: widget.args.pharmacyId,
          scientificName: _scientific.text,
          tradeName: _trade.text,
          formStrength: _strength.text,
          quantity: quantity,
          price: price,
        ));
      }

      // مطابقة طلبات المتابعة إن أصبح الدواء متوفراً الآن.
      var notified = 0;
      try {
        final pharmacy =
            await widget.pharmacies.getPharmacy(widget.args.pharmacyId);
        if (pharmacy != null) {
          notified = await widget.matcher.onItemSaved(
            item: saved,
            previous: _existing,
            pharmacy: pharmacy,
          );
        }
      } catch (_) {
        // فشل الإشعار لا يلغي الحفظ.
      }

      if (!mounted) return;
      final base = _isEdit ? 'تم تحديث الدواء' : 'تمت إضافة الدواء';
      showAppSnackBar(
        context,
        notified > 0 ? '$base • أُرسل إشعار لـ $notified من المتابعين' : base,
      );
      Navigator.pop(context, true);
    } on InventoryException catch (e) {
      if (mounted) showAppSnackBar(context, e.message);
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'حدث خطأ غير متوقع، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final item = _existing;
    if (item == null || _busy) return;

    final ok = await confirmDialog(
      context,
      title: 'حذف الدواء',
      message: 'هل تريد حذف «${item.scientificName} ${item.formStrength}» '
          'من مخزونك؟',
      confirmLabel: 'حذف',
      destructive: true,
    );
    if (!ok || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.inventory.deleteItem(item.itemId);
      if (!mounted) return;
      showAppSnackBar(context, 'تم حذف الدواء');
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showAppSnackBar(context, 'تعذر حذف الدواء، حاول مرة أخرى');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PageAppBar(title: _isEdit ? 'تعديل دواء' : 'إضافة دواء'),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 14.7, 24, 32 + bottomInset),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LabeledTextField(
                      label: 'الاسم العلمي',
                      controller: _scientific,
                      focusNode: _scientificFocus,
                      hint: 'مثال: باراسيتامول',
                      icon: Icons.search,
                      iconColor: AppColors.teal,
                      textInputAction: TextInputAction.next,
                      validator: Validators.scientificName,
                      onChanged: _onScientificChanged,
                    ),
                    if (_suggestions.isNotEmpty) ...[
                      const SizedBox(height: 2.5),
                      _SuggestionsBox(
                        suggestions: _suggestions,
                        current: _scientific.text,
                        onSelected: _pickSuggestion,
                      ),
                    ],
                    const SizedBox(height: 12),
                    LabeledTextField(
                      label: 'الاسم التجاري',
                      controller: _trade,
                      hint: 'مثال: بنادول',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    LabeledTextField(
                      label: 'الشكل والتركيز',
                      controller: _strength,
                      hint: 'مثال: أقراص 500 مجم',
                      textInputAction: TextInputAction.next,
                      validator: Validators.formStrength,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: LabeledTextField(
                            label: 'الكمية (علبة)',
                            controller: _quantity,
                            hint: '0',
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            validator: Validators.quantity,
                          ),
                        ),
                        const SizedBox(width: 21),
                        Expanded(
                          child: LabeledTextField(
                            label: 'السعر (جنيه)',
                            controller: _price,
                            hint: '0',
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            textInputAction: TextInputAction.done,
                            onSubmitted: _save,
                            validator: Validators.price,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 43.6),
                    DarkButton(label: 'حفظ', busy: _busy, onPressed: _save),
                    const SizedBox(height: 17.4),
                    SecondaryButton(
                      label: 'إلغاء',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 46),
                      Center(
                        child: LinkButton(
                          label: 'حذف الدواء',
                          color: AppColors.stockOut,
                          onPressed: _delete,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// قائمة اقتراحات الأسماء العلمية تحت الحقل. الصف المطابق تماماً لما كُتب
/// بلون داكن وبقية الصفوف رمادية.
class _SuggestionsBox extends StatelessWidget {
  const _SuggestionsBox({
    required this.suggestions,
    required this.current,
    required this.onSelected,
  });

  final List<String> suggestions;
  final String current;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final currentKey = normalizeKey(current);

    // TextFieldTapRegion: الضغط هنا لا يُعدّ ضغطاً خارج الحقل،
    // فلا يفقد الحقل التركيز قبل أن يكتمل الاختيار.
    return TextFieldTapRegion(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Column(
          children: [
            for (final s in suggestions)
              InkWell(
                onTap: () => onSelected(s),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Text(
                    s,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.2,
                      color: normalizeKey(s) == currentKey
                          ? AppColors.textDark
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
