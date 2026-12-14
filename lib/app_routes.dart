/// أسماء مسارات الشاشات. تُضاف الشاشات القادمة هنا واحدة تلو الأخرى.
class AppRoutes {
  static const home = '/';
  static const results = '/results'; // شاشة 2 (تستلم نص البحث كـ arguments)
  static const pharmacyDetails = '/pharmacy-details'; // شاشة 3 (تستلم SearchResult)
  static const notAvailable = '/not-available'; // شاشة 4 (تستلم نص البحث)
  static const notifications = '/notifications'; // شاشة 5
  static const login = '/login'; // شاشة 6
  static const register = '/register'; // شاشة 7
  static const profileSetup = '/profile-setup'; // شاشة 8
  static const inventory = '/inventory'; // شاشة 9 (تستلم AuthResult)
  static const itemForm = '/item-form'; // شاشة 10 (تستلم ItemFormArgs)
}
