import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_routes.dart';
import 'data/auth_service.dart';
import 'models/item_form_args.dart';
import 'models/search_result.dart';
import 'screens/home_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/item_form_screen.dart';
import 'screens/login_screen.dart';
import 'screens/not_available_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/pharmacy_details_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/results_screen.dart';
import 'theme/app_colors.dart';
import 'widgets/coming_soon_screen.dart';

class PharmacyApp extends StatelessWidget {
  const PharmacyApp({super.key, this.navigatorKey, this.messengerKey});

  /// مفتاحان يستعملهما استقبال الإشعارات لفتح الشاشات وعرض الرسائل من خارج الواجهة.
  final GlobalKey<NavigatorState>? navigatorKey;
  final GlobalKey<ScaffoldMessengerState>? messengerKey;

  // عناوين الشاشات التي لم تُبنَ بعد.
  static const _pending = {
  };

  static String? _detailsFor(Object? arg) {
    if (arg is String) return 'نص البحث: $arg';
    if (arg is SearchResult) return 'الصيدلية: ${arg.pharmacy.name}';
    if (arg is AuthResult) return 'معرّف الصيدلية: ${arg.pharmacyId}';
    if (arg is ItemFormArgs) {
      return arg.isEditing
          ? 'تعديل: ${arg.item!.scientificName}'
          : 'إضافة صنف جديد';
    }
    return null;
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(
            builder: (_) => const HomeScreen(), settings: settings);

      case AppRoutes.results:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => ResultsScreen(query: arg is String ? arg : ''),
          settings: settings,
        );

      case AppRoutes.pharmacyDetails:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => arg is SearchResult
              ? PharmacyDetailsScreen(result: arg)
              : const ComingSoonScreen(
                  title: 'تفاصيل الصيدلية',
                  details: 'لم تصل بيانات الصيدلية المختارة',
                ),
          settings: settings,
        );

      case AppRoutes.inventory:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) =>
              InventoryScreen(pharmacyId: arg is AuthResult ? arg.pharmacyId : ''),
          settings: settings,
        );

      case AppRoutes.login:
        return MaterialPageRoute(
            builder: (_) => LoginScreen(), settings: settings);

      case AppRoutes.register:
        return MaterialPageRoute(
            builder: (_) => RegisterScreen(), settings: settings);

      case AppRoutes.profileSetup:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) =>
              ProfileScreen(pharmacyId: arg is AuthResult ? arg.pharmacyId : ''),
          settings: settings,
        );

      case AppRoutes.notAvailable:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => NotAvailableScreen(query: arg is String ? arg : ''),
          settings: settings,
        );

      case AppRoutes.notifications:
        return MaterialPageRoute(
            builder: (_) => NotificationsScreen(), settings: settings);

      case AppRoutes.itemForm:
        final arg = settings.arguments;
        return MaterialPageRoute(
          builder: (_) => ItemFormScreen(
            args: arg is ItemFormArgs ? arg : const ItemFormArgs(pharmacyId: ''),
          ),
          settings: settings,
        );

      // ↓ كل شاشة جديدة تُضاف هنا كـ case قبل الافتراضي ↓

      default:
        return MaterialPageRoute(
          builder: (_) => ComingSoonScreen(
            title: _pending[settings.name] ?? 'شاشة',
            details: _detailsFor(settings.arguments),
          ),
          settings: settings,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      title: 'صيدليتي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy),
        scaffoldBackgroundColor: Colors.white,
      ),
      // اللغة العربية تفعّل الاتجاه من اليمين إلى اليسار تلقائياً.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.home,
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
