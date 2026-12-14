import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../core/phone_launcher.dart';
import '../data/inventory_repository.dart';
import '../models/search_result.dart';
import '../theme/app_colors.dart';
import '../widgets/page_app_bar.dart';
import '../widgets/pharmacy_result_card.dart';
import '../services.dart';

/// نص عدد النتائج مع صيغة العدد الصحيحة في العربية.
String pharmaciesCountText(int n) {
  if (n == 1) return 'تم العثور على صيدلية واحدة';
  if (n == 2) return 'تم العثور على صيدليتين';
  if (n >= 3 && n <= 10) return 'تم العثور على $n صيدليات';
  return 'تم العثور على $n صيدلية';
}

/// الشاشة 2 — نتائج البحث: الصيدليات التي يتوفر لديها الدواء المطلوب.
/// - «تفاصيل» ← شاشة تفاصيل الصيدلية.
/// - «اتصال» ← فتح تطبيق الاتصال برقم الصيدلية.
/// - لا نتائج ← شاشة «الدواء غير متوفر».
class ResultsScreen extends StatefulWidget {
  ResultsScreen({
    super.key,
    required this.query,
    InventoryRepository? repository,
    PhoneCaller? onCall,
  })  : repository = repository ?? Services.inventory,
        onCall = onCall ?? callPhone;

  final String query;
  final InventoryRepository repository;
  final PhoneCaller onCall;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late Future<List<SearchResult>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<SearchResult>> _load() async {
    final results = await widget.repository.searchAvailable(widget.query);
    if (results.isEmpty && mounted) {
      // لا نتائج ← «الدواء غير متوفر» (تحلّ محل هذه الشاشة فيرجع الرجوع للرئيسية).
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.notAvailable,
        arguments: widget.query,
      );
    }
    return results;
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PageAppBar(title: 'نتائج البحث'),
      body: FutureBuilder<List<SearchResult>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('تعذر تحميل النتائج',
                      style: TextStyle(color: AppColors.stockOut)),
                  TextButton(
                      onPressed: _retry, child: const Text('إعادة المحاولة')),
                ],
              ),
            );
          }
          final results = snapshot.data;
          // أثناء التحميل، أو ريثما يتم الانتقال عند غياب النتائج.
          if (results == null || results.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.teal),
            );
          }
          return _ResultsList(
            query: widget.query,
            results: results,
            onCall: (phone) => widget.onCall(context, phone),
            onDetails: (r) => Navigator.pushNamed(
              context,
              AppRoutes.pharmacyDetails,
              arguments: r,
            ),
          );
        },
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({
    required this.query,
    required this.results,
    required this.onCall,
    required this.onDetails,
  });

  final String query;
  final List<SearchResult> results;
  final void Function(String phone) onCall;
  final void Function(SearchResult result) onDetails;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset),
      children: [
        _QueryBar(query: query),
        const SizedBox(height: 11),
        Text(
          pharmaciesCountText(results.length),
          style: const TextStyle(
              color: AppColors.textMuted, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < results.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == results.length - 1 ? 0 : 19),
            child: PharmacyResultCard(
              result: results[i],
              onDetails: () => onDetails(results[i]),
              onCall: () => onCall(results[i].pharmacy.phone),
            ),
          ),
      ],
    );
  }
}

/// شريط يعرض الدواء المبحوث عنه (للعرض فقط).
class _QueryBar extends StatelessWidget {
  const _QueryBar({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'الدواء المبحوث عنه: $query',
      child: Container(
        height: 40,
        padding: const EdgeInsetsDirectional.only(start: 10, end: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 24, color: AppColors.teal),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                query,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textDark, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
