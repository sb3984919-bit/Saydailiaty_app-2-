import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../core/text_utils.dart';
import '../data/inventory_repository.dart';
import '../data/notification_repository.dart';
import '../data/pharmacy_repository.dart';
import '../models/notification_request.dart';
import '../models/search_result.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/follow_chip.dart';
import '../widgets/notification_card.dart';
import '../widgets/page_app_bar.dart';
import '../services.dart';

class _Data {
  const _Data(this.pending, this.received);
  final List<NotificationRequest> pending;
  final List<NotificationRequest> received;
}

/// الشاشة 5 — الإشعارات.
/// - «×» بجانب دواء قيد المتابعة ← إلغاء المتابعة.
/// - «عرض الصيدلية» في إشعار ← شاشة تفاصيل الصيدلية (ويُعلَّم الإشعار مقروءاً).
/// - الضغط على إشعار النظام الوارد يفتح هذه الشاشة (يُربط مع FCM لاحقاً).
class NotificationsScreen extends StatefulWidget {
  NotificationsScreen({
    super.key,
    NotificationRepository? notifications,
    InventoryRepository? inventory,
    PharmacyRepository? pharmacies,
    DateTime Function()? now,
  })  : notifications = notifications ?? Services.notifications,
        inventory = inventory ?? Services.inventory,
        pharmacies = pharmacies ?? Services.pharmacies,
        now = now ?? DateTime.now;

  final NotificationRepository notifications;
  final InventoryRepository inventory;
  final PharmacyRepository pharmacies;

  /// الوقت الحالي (قابل للحقن في الاختبارات لحساب الوقت النسبي).
  final DateTime Function() now;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<_Data> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async => _Data(
        await widget.notifications.listPending(),
        await widget.notifications.listReceived(),
      );

  void _reload() => setState(() => _future = _load());

  /// «×»: إلغاء متابعة الدواء.
  Future<void> _cancel(NotificationRequest request) async {
    try {
      await widget.notifications.cancel(request.requestId);
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'تعذر إلغاء المتابعة، حاول مرة أخرى');
      return;
    }
    if (!mounted) return;
    showAppSnackBar(context, 'تم إلغاء متابعة «${request.medicineName}»');
    _reload();
  }

  /// الصنف المطابق للإشعار في الصيدلية التي توفر فيها الدواء، لعرض تفاصيلها.
  Future<SearchResult?> _resultFor(NotificationRequest request) async {
    final pharmacyId = request.matchedPharmacyId;
    if (pharmacyId == null) return null;

    final pharmacy = await widget.pharmacies.getPharmacy(pharmacyId);
    if (pharmacy == null) return null;

    final items = (await widget.inventory.listByPharmacy(pharmacyId))
        .where((i) => i.matchesQuery(request.medicineName))
        .toList();
    if (items.isEmpty) return null;

    // المتوفر فعلاً أولاً.
    items.sort((a, b) =>
        (b.quantity > 0 ? 1 : 0).compareTo(a.quantity > 0 ? 1 : 0));
    return SearchResult(item: items.first, pharmacy: pharmacy);
  }

  /// «عرض الصيدلية» ← تفاصيل الصيدلية.
  Future<void> _view(NotificationRequest request) async {
    try {
      final result = await _resultFor(request);
      if (!mounted) return;
      if (result == null) {
        showAppSnackBar(context, 'لم يعد الدواء مسجلاً في هذه الصيدلية');
        return;
      }
      await widget.notifications.markRead(request.requestId);
      if (!mounted) return;
      _reload();
      await Navigator.pushNamed(context, AppRoutes.pharmacyDetails,
          arguments: result);
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'تعذر فتح الصيدلية، حاول مرة أخرى');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PageAppBar(title: 'الإشعارات'),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تعذر تحميل الإشعارات',
                      style: TextStyle(color: AppColors.stockOut)),
                  TextButton(
                      onPressed: _reload, child: const Text('إعادة المحاولة')),
                ],
              ),
            );
          }
          final data = snapshot.data;
          if (data == null) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.teal));
          }
          return _content(data);
        },
      ),
    );
  }

  Widget _content(_Data data) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final now = widget.now();

    const sectionStyle = TextStyle(
        color: AppColors.textDark,
        fontSize: 15,
        fontWeight: FontWeight.bold,
        height: 1.3);
    const hintStyle =
        TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5);

    return RefreshIndicator(
      onRefresh: () async {
        _reload();
        await _future;
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 16.7, 16, 24 + bottomInset),
        children: [
          const Text('أدوية قيد المتابعة', style: sectionStyle),
          const SizedBox(height: 6),
          if (data.pending.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'لا توجد أدوية قيد المتابعة. اطلب الإشعار عند البحث عن دواء غير متوفر.',
                style: hintStyle,
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final r in data.pending)
                  FollowChip(
                    label: r.medicineName,
                    onRemove: () => _cancel(r),
                  ),
              ],
            ),
          const SizedBox(height: 27),
          const Text('آخر الإشعارات', style: sectionStyle),
          const SizedBox(height: 10),
          if (data.received.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Text('لا توجد إشعارات بعد', style: hintStyle),
            ),
          for (var i = 0; i < data.received.length; i++)
            Padding(
              padding: EdgeInsets.only(
                  bottom: i == data.received.length - 1 ? 0 : 12),
              child: NotificationCard(
                title: data.received[i].title ?? 'إشعار',
                body: data.received[i].body ?? '',
                timeText: relativeTimeText(
                    data.received[i].sentAt ?? data.received[i].createdAt, now),
                unread: !data.received[i].isRead,
                onView: () => _view(data.received[i]),
              ),
            ),
        ],
      ),
    );
  }
}
