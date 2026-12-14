import 'package:flutter/material.dart';

/// ألوان مأخوذة مباشرة من تصاميم الشاشات.
class AppColors {
  // عامة
  static const navy = Color(0xFF1B2A5E); // الترويسات
  static const teal = Color(0xFF1EA7AD); // الأزرار والأيقونات
  static const tealText = Color(0xFF168A90); // نص وأيقونة شرائح المتابعة
  static const notificationRead = Color(0xFF9AA3C0); // دائرة الإشعار المقروء
  static const tealSoft = Color(0xFFE6F5F6); // خلفية دوائر الأيقونات
  static const pageBackground = Color(0xFFF4F6FA); // خلفية الشاشات الداخلية
  static const border = Color(0xFFD2D6E4); // حدود البطاقات والحقول
  static const textDark = Color(0xFF1A1A2E); // النصوص الأساسية
  static const textMuted = Color(0xFF858A9F); // النصوص الثانوية
  static const fieldIcon = Color(0xFF8E93A6); // أيقونات حقول الإدخال

  // الشاشة 1
  static const darkButton = Color(0xFF0C0A2A); // زرا الدخول والتسجيل
  static const subtitle = Color(0xFFD8DCEE); // النص الفرعي في الترويسة
  static const hint = Color(0xFF9399B0); // نص الإرشاد داخل خانة البحث
  static const note = Color(0xFF717790); // الملاحظة أسفل الأزرار
  static const badge = Color(0xFFD64545); // نقطة الإشعار الحمراء

  // حالات التوفر
  static const stockAvailable = Color(0xFF2E9E5B); // متوفر
  static const stockLow = Color(0xFFE5A100); // كمية قليلة
  static const stockOut = Color(0xFFD64545); // نافد
}
