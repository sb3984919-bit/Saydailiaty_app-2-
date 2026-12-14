import '../core/text_utils.dart';

/// دليل أسماء الأدوية لاقتراحها أثناء الكتابة (في شاشة الدواء وفي البحث).
/// يمكن لاحقاً جلبه من Firestore (مثلاً الأسماء المسجلة في كل الصيدليات).
abstract class MedicineCatalog {
  /// حتى 5 اقتراحات. [includeTradeNames] يضيف الأسماء التجارية (للبحث).
  Future<List<String>> suggest(String query, {bool includeTradeNames = false});
}

class SampleMedicineCatalog implements MedicineCatalog {
  const SampleMedicineCatalog();

  static const _maxSuggestions = 5;

  static const _scientificNames = [
    'باراسيتامول',
    'باراسيتامول + كافيين',
    'إيبوبروفين',
    'ديكلوفيناك',
    'أسبرين',
    'أموكسيسيلين',
    'أموكسيسيلين + كلافيولانيك أسيد',
    'أزيثروميسين',
    'سيبروفلوكساسين',
    'سيفترياكسون',
    'ميترونيدازول',
    'أوميبرازول',
    'إيزوميبرازول',
    'ميتفورمين',
    'جليبنكلاميد',
    'أنسولين جلارجين',
    'أملوديبين',
    'أتينولول',
    'لوسارتان',
    'أتورفاستاتين',
    'سالبيوتامول',
    'سيتريزين',
    'لوراتادين',
    'فيتامين د3',
    'حمض الفوليك',
  ];

  static const _tradeNames = [
    'بنادول',
    'كاليبول',
    'بروفين',
    'فولتارين',
    'أموكسيل',
    'أوغمنتين',
    'لوسك',
    'جلوكوفاج',
    'لانتوس',
    'نورفاسك',
    'ليبيتور',
    'فنتولين',
    'زيرتك',
    'سيبرو',
  ];

  /// الترتيب: المطابق تماماً، ثم ما يبدأ بالنص، ثم ما يحتويه، ثم الأقرب
  /// إملائياً (لتصحيح الأخطاء مثل «باراسيتمول» ← «باراسيتامول»).
  @override
  Future<List<String>> suggest(
    String query, {
    bool includeTradeNames = false,
  }) async {
    final q = normalizeKey(query);
    if (q.isEmpty) return const [];

    final names = [
      ..._scientificNames,
      if (includeTradeNames) ..._tradeNames,
    ];

    final exact = <String>[];
    final starts = <String>[];
    final contains = <String>[];
    for (final name in names) {
      final key = normalizeKey(name);
      if (key == q) {
        exact.add(name);
      } else if (key.startsWith(q)) {
        starts.add(name);
      } else if (key.contains(q)) {
        contains.add(name);
      }
    }

    final result = <String>[...exact, ...starts, ...contains];

    // تصحيح إملائي إن بقي مكان في القائمة.
    final maxDistance = q.length >= 6 ? 2 : (q.length >= 4 ? 1 : 0);
    if (result.length < _maxSuggestions && maxDistance > 0) {
      final fuzzy = <(String, int)>[];
      for (final name in names) {
        if (result.contains(name)) continue;
        final key = normalizeKey(name);
        // نقارن بالاسم كاملاً وبمطلعه بطول ما كُتب (للكتابة غير المكتملة).
        final prefix = key.length > q.length ? key.substring(0, q.length) : key;
        final d = _min(_distance(q, key), _distance(q, prefix));
        if (d <= maxDistance) fuzzy.add((name, d));
      }
      fuzzy.sort((a, b) => a.$2.compareTo(b.$2));
      result.addAll(fuzzy.map((e) => e.$1));
    }

    return result.take(_maxSuggestions).toList();
  }

  static int _min(int a, int b) => a < b ? a : b;

  /// مسافة ليفنشتاين: أقل عدد من الإدخال/الحذف/الاستبدال لتحويل نص إلى آخر.
  static int _distance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var previous = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final current = List<int>.filled(b.length + 1, 0);
      current[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        current[j] = _min(
          _min(current[j - 1] + 1, previous[j] + 1),
          previous[j - 1] + cost,
        );
      }
      previous = current;
    }
    return previous[b.length];
  }
}
