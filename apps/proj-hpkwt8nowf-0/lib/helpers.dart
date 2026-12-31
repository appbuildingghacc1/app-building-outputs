import 'package:flutter/material.dart';

Color readableAccent(BuildContext context, Color base) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? Color.lerp(base, Colors.white, 0.42)! : base;
}

IconData featureIcon(String feature, int index) {
  if (feature.contains('منتج') || feature.contains('سلة')) {
    return Icons.shopping_bag_rounded;
  }
  if (feature.contains('مقال') || feature.contains('نبذة')) {
    return Icons.article_rounded;
  }
  if (feature.contains('مهم') ||
      feature.contains('تقدم') ||
      feature.contains('تذكير')) {
    return Icons.task_alt_rounded;
  }
  if (feature.contains('موعد') || feature.contains('حجز') || feature.contains('تأكيد')) {
    return Icons.event_available_rounded;
  }
  if (feature.contains('خدم')) {
    return Icons.design_services_rounded;
  }
  if (feature.contains('صور') || feature.contains('ألبوم')) {
    return Icons.photo_library_rounded;
  }
  if (feature.contains('وصف') ||
      feature.contains('تحضير') ||
      feature.contains('تصنيف')) {
    return Icons.restaurant_menu_rounded;
  }
  if (feature.contains('تواصل') ||
      feature.contains('مشاركة') ||
      feature.contains('محادث')) {
    return Icons.forum_rounded;
  }
  if (feature.contains('دفع') ||
      feature.contains('سعر') ||
      feature.contains('شراء')) {
    return Icons.payments_rounded;
  }
  const fallback = [
    Icons.widgets_rounded,
    Icons.bolt_rounded,
    Icons.star_rounded,
    Icons.favorite_rounded,
    Icons.explore_rounded,
  ];
  return fallback[index % fallback.length];
}

String featureCountLabel(int count) {
  if (count == 1) return 'ميزة واحدة';
  if (count == 2) return 'ميزتان';
  if (count >= 3 && count <= 10) return '$count مزايا';
  return '$count ميزة';
}

String formatRelativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) return 'قبل ${diff.inHours} ساعة';
  return 'قبل ${diff.inDays} يوم';
}
