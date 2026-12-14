/// دوال التحقق من المدخلات. كل دالة تعيد رسالة الخطأ أو null إذا كانت القيمة سليمة.
/// القيود مأخوذة من قاموس البيانات في التحليل (جدول 3-13).
class Validators {
  static const minPasswordLength = 6;

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'البريد الإلكتروني مطلوب';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  /// عند الدخول يكفي ألا تكون كلمة المرور فارغة.
  static String? passwordRequired(String? v) {
    if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
    return null;
  }

  /// كلمة مرور جديدة: 6 أحرف على الأقل.
  static String? newPassword(String? v) {
    if (v == null || v.isEmpty) return 'كلمة المرور مطلوبة';
    if (v.length < minPasswordLength) {
      return 'كلمة المرور يجب ألا تقل عن $minPasswordLength أحرف';
    }
    return null;
  }

  /// تأكيد كلمة المرور: مطلوب ويطابق [original].
  static String? Function(String?) confirmPassword(String Function() original) {
    return (v) {
      if (v == null || v.isEmpty) return 'تأكيد كلمة المرور مطلوب';
      if (v != original()) return 'كلمتا المرور غير متطابقتين';
      return null;
    };
  }

  /// اسم الصيدلية: إلزامي، من 3 إلى 60 حرفاً.
  static String? pharmacyName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'اسم الصيدلية مطلوب';
    if (t.length < 3 || t.length > 60) {
      return 'اسم الصيدلية يجب أن يكون من 3 إلى 60 حرفاً';
    }
    return null;
  }

  /// رقم الهاتف: إلزامي، 10 أرقام.
  static String? phone(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'رقم الهاتف مطلوب';
    if (!RegExp(r'^\d{10}$').hasMatch(t)) {
      return 'رقم الهاتف يجب أن يتكون من 10 أرقام';
    }
    return null;
  }

  /// عنوان الصيدلية: إلزامي، حتى 120 حرفاً.
  static String? address(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'العنوان مطلوب';
    if (t.length > 120) return 'العنوان يجب ألا يتجاوز 120 حرفاً';
    return null;
  }

  // ---------- الصنف الدوائي ----------
  static String? scientificName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'الاسم العلمي مطلوب';
    if (t.length > 100) return 'الاسم العلمي طويل جداً (100 حرف كحد أقصى)';
    return null;
  }

  static String? formStrength(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'الشكل والتركيز مطلوب';
    if (t.length > 60) return 'الشكل والتركيز طويل جداً (60 حرفاً كحد أقصى)';
    return null;
  }

  /// الكمية: عدد صحيح من 0 إلى مليون.
  static String? quantity(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'الكمية مطلوبة';
    final n = parseInt(t);
    if (n == null) return 'الكمية يجب أن تكون عدداً صحيحاً';
    if (n < 0) return 'الكمية لا يمكن أن تكون سالبة';
    if (n > 1000000) return 'الكمية كبيرة جداً';
    return null;
  }

  /// السعر: رقم لا يقل عن صفر.
  static String? price(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'السعر مطلوب';
    final n = parseNumber(t);
    if (n == null) return 'السعر يجب أن يكون رقماً';
    if (n < 0) return 'السعر لا يمكن أن يكون سالباً';
    if (n > 100000000) return 'السعر كبير جداً';
    return null;
  }

  // ---------- تحويل الأرقام ----------
  /// يحوّل الأرقام العربية الهندية (٠-٩) إلى لاتينية.
  static String _digits(String s) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    var out = s;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(ar[i], '$i');
    }
    return out;
  }

  static int? parseInt(String? v) =>
      v == null ? null : int.tryParse(_digits(v.trim()));

  static double? parseNumber(String? v) => v == null
      ? null
      : double.tryParse(
          _digits(v.trim()).replaceAll('٫', '.').replaceAll(',', '.'));
}
