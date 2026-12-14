import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../core/text_utils.dart';
import '../data/notification_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/bell_off_icon.dart';
import '../widgets/page_app_bar.dart';
import '../widgets/secondary_button.dart';
import '../widgets/teal_button.dart';
import '../services.dart';

/// الشاشة 4 — الدواء غير متوفر.
/// - «أشعرني عند التوفر» ← حفظ طلب الإشعار (NotificationRequest) ثم شاشة الإشعارات.
///   وعندما يتوفر الدواء في أي صيدلية يتحول الطلب إلى إشعار وارد.
/// - «بحث عن دواء آخر» ← الشاشة الرئيسية.
class NotAvailableScreen extends StatefulWidget {
  NotAvailableScreen({
    super.key,
    required this.query,
    NotificationRepository? notifications,
  }) : notifications = notifications ?? Services.notifications;

  /// اسم الدواء المبحوث عنه.
  final String query;
  final NotificationRepository notifications;

  @override
  State<NotAvailableScreen> createState() => _NotAvailableScreenState();
}

class _NotAvailableScreenState extends State<NotAvailableScreen> {
  bool _busy = false;

  String get _drug => widget.query.trim();

  Future<void> _notifyMe() async {
    if (_busy || _drug.isEmpty) return;
    setState(() => _busy = true);

    try {
      final key = normalizeKey(_drug);
      final alreadyFollowing = (await widget.notifications.listPending())
          .any((r) => r.searchKey == key);
      await widget.notifications.createRequest(_drug);

      if (!mounted) return;
      showAppSnackBar(
        context,
        alreadyFollowing
            ? 'هذا الدواء قيد المتابعة بالفعل'
            : 'تم تسجيل طلبك، سنخبرك عند توفر الدواء',
      );
      // نستبدل الشاشة، فيعود المستخدم من الإشعارات إلى الرئيسية.
      Navigator.pushReplacementNamed(context, AppRoutes.notifications);
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'تعذر حفظ الطلب، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _searchAnother() => Navigator.pushNamedAndRemoveUntil(
      context, AppRoutes.home, (route) => false);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PageAppBar(title: 'نتائج البحث'),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: EdgeInsets.fromLTRB(30, 63.6, 30, 32 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: BellOffIcon()),
                  const SizedBox(height: 34.9),
                  const Text(
                    'الدواء غير متوفر حالياً',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    _drug.isEmpty
                        ? 'لا توجد صيدليات يتوفر لديها هذا الدواء في الوقت الحالي'
                        : 'لا توجد صيدليات يتوفر لديها دواء «$_drug» في الوقت الحالي',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13, height: 1.6),
                  ),
                  const SizedBox(height: 25.5),
                  TealButton(
                    label: 'أشعرني عند التوفر',
                    icon: Icons.notifications,
                    height: 50,
                    busy: _busy,
                    onPressed: _drug.isEmpty ? null : _notifyMe,
                  ),
                  const SizedBox(height: 19.7),
                  SecondaryButton(
                    label: 'بحث عن دواء آخر',
                    height: 47,
                    borderColor: AppColors.darkButton,
                    onPressed: _searchAnother,
                  ),
                  const SizedBox(height: 40.3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.tealSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'سيصلك إشعار فور إضافة الدواء أو تحديث كميته في أي صيدلية مسجلة بالنظام',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppColors.tealText, fontSize: 12.5, height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
