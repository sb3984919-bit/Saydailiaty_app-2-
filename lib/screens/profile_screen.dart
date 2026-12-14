import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_routes.dart';
import '../core/validators.dart';
import '../data/auth_service.dart';
import '../data/geolocator_location_service.dart';
import '../data/location_service.dart';
import '../data/pharmacy_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/dark_button.dart';
import '../widgets/labeled_text_field.dart';
import '../widgets/map_preview.dart';
import '../widgets/page_app_bar.dart';
import '../widgets/teal_button.dart';
import '../services.dart';

/// الشاشة 8 — إعداد ملف الصيدلية عند أول استخدام.
/// - «تحديد موقعي الحالي» ← قراءة إحداثيات GPS بعد موافقة المستخدم.
/// - «حفظ ومتابعة» ← حفظ الملف ثم شاشة المخزون.
class ProfileScreen extends StatefulWidget {
  ProfileScreen({
    super.key,
    required this.pharmacyId,
    PharmacyRepository? repository,
    LocationService? locationService,
  })  : repository = repository ?? Services.pharmacies,
        locationService = locationService ?? GeolocatorLocationService();

  final String pharmacyId;
  final PharmacyRepository repository;
  final LocationService locationService;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _hours = TextEditingController();

  GeoPoint? _location;
  String? _locationError;

  bool _loading = true;
  bool _loadFailed = false;
  bool _locating = false;
  bool _saving = false;

  /// صحيح إن كان الملف مكتملاً من قبل (أي نعدّل بيانات موجودة لا نملأها لأول مرة).
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    _hours.dispose();
    super.dispose();
  }

  /// تحميل بيانات الصيدلية لملء الحقول (الاسم والهاتف من التسجيل).
  Future<void> _load() async {
    try {
      final pharmacy = await widget.repository.getPharmacy(widget.pharmacyId);
      if (!mounted) return;
      if (pharmacy == null) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
        return;
      }
      _name.text = pharmacy.name;
      _phone.text = pharmacy.phone;
      _address.text = pharmacy.address ?? '';
      _hours.text = pharmacy.workingHours ?? '';
      _isEditing = pharmacy.isProfileComplete;
      if (pharmacy.latitude != null && pharmacy.longitude != null) {
        _location = GeoPoint(pharmacy.latitude!, pharmacy.longitude!);
      }
      setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    _load();
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final point = await widget.locationService.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _location = point;
        _locationError = null;
      });
      showAppSnackBar(context, 'تم تحديد موقعك');
    } on LocationException catch (e) {
      if (mounted) showAppSnackBar(context, e.message);
    } catch (_) {
      if (mounted) {
        showAppSnackBar(context, 'تعذر تحديد موقعك، حاول مرة أخرى');
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final formOk = _form.currentState!.validate();
    setState(() {
      _locationError = _location == null
          ? 'حدد موقع الصيدلية بالضغط على «تحديد موقعي الحالي»'
          : null;
    });
    if (!formOk || _location == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final saved = await widget.repository.saveProfile(
        pharmacyId: widget.pharmacyId,
        name: _name.text,
        phone: _phone.text,
        address: _address.text,
        workingHours: _hours.text,
        latitude: _location!.latitude,
        longitude: _location!.longitude,
      );
      if (!mounted) return;
      if (_isEditing) {
        // تعديل من شاشة المخزون: نرجع إليها.
        showAppSnackBar(context, 'تم حفظ التعديلات');
        Navigator.pop(context);
      } else {
        // أول مرة: نُبقي الرئيسية أسفل الشاشة الجديدة ونزيل شاشة الملف.
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.inventory,
          (r) => r.settings.name == AppRoutes.home,
          arguments:
              AuthResult(pharmacyId: saved.pharmacyId, profileComplete: true),
        );
      }
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'تعذر حفظ الملف، حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PageAppBar(
        title: 'إعداد ملف الصيدلية',
        subtitle:
            _isEditing ? 'تعديل بيانات الصيدلية' : 'الخطوة الأخيرة قبل البدء',
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.teal));
    }
    if (_loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('تعذر تحميل بيانات الصيدلية',
                style: TextStyle(color: AppColors.stockOut)),
            TextButton(onPressed: _retry, child: const Text('إعادة المحاولة')),
          ],
        ),
      );
    }

    final bottomInset = MediaQuery.of(context).padding.bottom;
    final location = _location;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 14.7, 24, 32 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LabeledTextField(
                        label: 'اسم الصيدلية',
                        controller: _name,
                        hint: 'مثال: صيدلية الشفاء',
                        icon: Icons.person_outline,
                        maxLength: 60,
                        textInputAction: TextInputAction.next,
                        validator: Validators.pharmacyName,
                      ),
                      const SizedBox(height: 12),
                      LabeledTextField(
                        label: 'العنوان',
                        controller: _address,
                        hint: 'مثال: حي الختمية – شارع السوق',
                        maxLength: 120,
                        textInputAction: TextInputAction.next,
                        validator: Validators.address,
                      ),
                      const SizedBox(height: 12),
                      LabeledTextField(
                        label: 'رقم الهاتف',
                        controller: _phone,
                        hint: '09XXXXXXXX',
                        icon: Icons.smartphone,
                        iconColor: AppColors.teal,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        textInputAction: TextInputAction.next,
                        validator: Validators.phone,
                      ),
                      const SizedBox(height: 12),
                      LabeledTextField(
                        label: 'ساعات العمل',
                        controller: _hours,
                        hint: 'مثال: 8 صباحاً – 11 مساءً',
                        icon: Icons.access_time,
                        maxLength: 60,
                        textInputAction: TextInputAction.done,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 19.5),
                const Text(
                  'موقع الصيدلية على الخريطة',
                  style: TextStyle(
                      color: AppColors.textMuted, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 2),
                MapPreview(
                  caption: location == null
                      ? null
                      : 'خط العرض ${location.latitude.toStringAsFixed(4)}'
                          ' • خط الطول ${location.longitude.toStringAsFixed(4)}',
                ),
                if (_locationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _locationError!,
                      style: const TextStyle(
                          color: AppColors.stockOut, fontSize: 12, height: 1.3),
                    ),
                  ),
                const SizedBox(height: 12.4),
                TealButton(
                  label: 'تحديد موقعي الحالي',
                  busy: _locating,
                  onPressed: _locate,
                ),
                const SizedBox(height: 28.7),
                DarkButton(
                  label: _isEditing ? 'حفظ التعديلات' : 'حفظ ومتابعة',
                  busy: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
