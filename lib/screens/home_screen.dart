import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_routes.dart';
import '../data/medicine_catalog.dart';
import '../theme/app_colors.dart';

// قياسات مأخوذة من التصميم (مقياس 360 × 720).
const double _headerHeight = 340; // ارتفاع الترويسة عند منتصف المنحنى
const double _curveDepth = 61; // عمق انحناء الحافة السفلية

/// الشاشة 1 — الرئيسية.
/// - المريض يبحث عن دواء دون تسجيل.
/// - الصيدلية تسجّل الدخول أو تنشئ حساباً.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.catalog = const SampleMedicineCatalog()});

  /// مصدر الاقتراحات والتكملة التلقائية في خانة البحث.
  final MedicineCatalog catalog;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// بحث ← شاشة النتائج.
  void _search() {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('اكتب اسم الدواء أولاً')));
      return;
    }
    Navigator.pushNamed(context, AppRoutes.results, arguments: query);
  }

  void _go(String route) => Navigator.pushNamed(context, route);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        // أيقونات شريط الحالة بيضاء فوق الترويسة الكحلية.
        value: SystemUiOverlayStyle.light
            .copyWith(statusBarColor: Colors.transparent),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _Header(
                controller: _controller,
                catalog: widget.catalog,
                onSearch: _search,
                onBell: () => _go(AppRoutes.notifications),
              ),
              const SizedBox(height: 60),
              _DarkButton(
                label: 'تسجيل الدخول',
                onPressed: () => _go(AppRoutes.login),
              ),
              const SizedBox(height: 20),
              _DarkButton(
                label: 'تسجيل صيدلية',
                onPressed: () => _go(AppRoutes.register),
              ),
              const SizedBox(height: 33),
              const Text(
                'الدخول والتسجيل مخصصان للصيدليات فقط\n'
                'البحث عن الدواء متاح دون تسجيل',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.note, fontSize: 13.5, height: 1.7),
              ),
              SizedBox(height: 32 + bottomInset),
            ],
          ),
        ),
      ),
    );
  }
}

/// الترويسة الكحلية المنحنية: الجرس والشعار والاسم وخانة البحث وزره.
class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.catalog,
    required this.onSearch,
    required this.onBell,
  });

  final TextEditingController controller;
  final MedicineCatalog catalog;
  final VoidCallback onSearch;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return ClipPath(
      clipper: const _HeaderClipper(),
      child: Container(
        color: AppColors.navy,
        width: double.infinity,
        height: _headerHeight + topInset,
        child: Stack(
          children: [
            // الجرس في الأعلى يميناً (موضع فيزيائي كما في التصميم).
            Positioned(
              top: topInset + 16,
              right: 14,
              child: _BellButton(onTap: onBell),
            ),
            Padding(
              padding: EdgeInsets.only(top: topInset + 40),
              child: Column(
                children: [
                  const _Logo(),
                  const SizedBox(height: 10),
                  const Text(
                    'صيدليتي',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'ابحث عن دوائك في صيدليات كسلا',
                    style: TextStyle(
                        color: AppColors.subtitle, fontSize: 15, height: 1.4),
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: _SearchField(
                      controller: controller,
                      catalog: catalog,
                      onSubmitted: onSearch,
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 110,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: onSearch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        textStyle: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                      child: const Text('بحث'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// قصّ الحافة السفلية على شكل قوس: أعمق نقطة في المنتصف.
class _HeaderClipper extends CustomClipper<Path> {
  const _HeaderClipper();

  @override
  Path getClip(Size size) {
    final edge = size.height - _curveDepth;
    return Path()
      ..lineTo(0, edge)
      ..quadraticBezierTo(
          size.width / 2, size.height + _curveDepth, size.width, edge)
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// جرس الإشعارات مع النقطة الحمراء (كما في التصميم).
class _BellButton extends StatelessWidget {
  const _BellButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'الإشعارات',
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            children: [
              const Center(
                child: Icon(Icons.notifications, color: Colors.white, size: 28),
              ),
              Positioned(
                top: 6,
                right: 8,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(
                    color: AppColors.badge,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// شعار التطبيق: دائرة بيضاء بعلامة زائد مجوّفة بالأزرق المخضر.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 27, height: 8, color: AppColors.teal),
          Container(width: 8, height: 27, color: AppColors.teal),
        ],
      ),
    );
  }
}

/// خانة البحث مع اقتراحات وتكملة تلقائية أثناء الكتابة لتجنب الإدخال الخاطئ.
/// تظهر الاقتراحات **فوق** الخانة (لا تغطي زر «بحث»)، والضغط على اقتراح
/// يكمل النص دون بدء البحث، ويبقى البحث بزر «بحث» أو زر لوحة المفاتيح.
class _SearchField extends StatefulWidget {
  const _SearchField({
    required this.controller,
    required this.catalog,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final MedicineCatalog catalog;
  final VoidCallback onSubmitted;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => RawAutocomplete<String>(
        textEditingController: widget.controller,
        focusNode: _focusNode,
        optionsViewOpenDirection: OptionsViewOpenDirection.up,
        optionsBuilder: (value) {
          final text = value.text.trim();
          if (text.length < 2) return const <String>[];
          return widget.catalog.suggest(text, includeTradeNames: true);
        },
        fieldViewBuilder: (context, controller, focusNode, _) => SizedBox(
          height: 48,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            textInputAction: TextInputAction.search,
            // زر البحث في لوحة المفاتيح يبحث بالنص المكتوب (لا يختار اقتراحاً).
            onSubmitted: (_) => widget.onSubmitted(),
            style: const TextStyle(fontSize: 16, color: AppColors.navy),
            decoration: InputDecoration(
              hintText: 'أدخل الاسم العلمي للدواء',
              hintStyle: const TextStyle(color: AppColors.hint, fontSize: 15),
              filled: true,
              fillColor: Colors.white,
              prefixIcon:
                  const Icon(Icons.search, color: AppColors.teal, size: 28),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 48, minHeight: 48),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        optionsViewBuilder: (context, onSelected, options) {
          // الاقتراح الأقرب يكون الأدنى (بجانب الخانة).
          final list = options.toList().reversed.toList();
          return Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                elevation: 6,
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth, maxHeight: 220),
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: ListView(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      children: [
                        for (final option in list)
                          InkWell(
                            onTap: () => onSelected(option),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 11),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      option,
                                      style: const TextStyle(
                                          fontSize: 15,
                                          color: AppColors.textDark),
                                    ),
                                  ),
                                  // سهم يشير إلى «أكمل الكتابة بهذا الاقتراح».
                                  const Icon(Icons.north_west,
                                      size: 16, color: AppColors.textMuted),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DarkButton extends StatelessWidget {
  const _DarkButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkButton,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        child: Text(label),
      ),
    );
  }
}
