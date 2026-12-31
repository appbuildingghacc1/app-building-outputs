import 'package:flutter/material.dart';

@immutable
class AppTemplate {
  const AppTemplate({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    required this.features,
  });

  final String id;
  final String name;
  final String tagline;
  final String description;
  final String category;
  final IconData icon;
  final Color color;
  final List<String> features;
}

class AppProject {
  AppProject({
    required this.id,
    required this.template,
    required this.name,
    required this.tagline,
    required this.accent,
    required this.features,
    required this.updatedAt,
  });

  final String id;
  final AppTemplate template;
  String name;
  String tagline;
  Color accent;
  Set<String> features;
  DateTime updatedAt;
}

class AccentChoice {
  const AccentChoice(this.name, this.color);

  final String name;
  final Color color;
}

const List<AccentChoice> accentChoices = [
  AccentChoice('بنفسجي', Color(0xFF4F46E5)),
  AccentChoice('أزرق', Color(0xFF1D4ED8)),
  AccentChoice('تركوازي', Color(0xFF0F766E)),
  AccentChoice('أخضر', Color(0xFF15803D)),
  AccentChoice('توتي', Color(0xFFBE123C)),
  AccentChoice('برتقالي', Color(0xFFC2410C)),
  AccentChoice('أرجواني', Color(0xFF7C3AED)),
  AccentChoice('عنبري', Color(0xFFB45309)),
];

const List<AppTemplate> appTemplates = [
  AppTemplate(
    id: 'store',
    name: 'متجر إلكتروني',
    tagline: 'واجهة أنيقة لعرض منتجاتك',
    description:
        'قالب متجر بسيط يعرض المنتجات والأقسام مع سلة تسوق جاهزة، مناسب لأول مشروع تجاري لك.',
    category: 'أعمال',
    icon: Icons.storefront_rounded,
    color: Color(0xFF4F46E5),
    features: ['منتجات', 'سلة تسوق', 'تواصل'],
  ),
  AppTemplate(
    id: 'blog',
    name: 'مدونة شخصية',
    tagline: 'مقالات وأفكار بتصميم نظيف',
    description:
        'شارك أفكارك ومقالاتك في مدونة هادئة التركيز، مع نبذة عنك ووسيلة للتواصل مع القراء.',
    category: 'شخصي',
    icon: Icons.edit_note_rounded,
    color: Color(0xFF7C3AED),
    features: ['مقالات', 'نبذة', 'تواصل'],
  ),
  AppTemplate(
    id: 'tasks',
    name: 'مدير المهام',
    tagline: 'قوائم مهام يومية بتقدم واضح',
    description:
        'نظّم يومك بقوائم مهام بسيطة، وتابع إنجازك مع تذكيرات لطيفة تبقيك على المسار.',
    category: 'إنتاجية',
    icon: Icons.task_alt_rounded,
    color: Color(0xFF0F766E),
    features: ['مهام', 'تقدم', 'تذكيرات'],
  ),
  AppTemplate(
    id: 'booking',
    name: 'حجز المواعيد',
    tagline: 'جدول مواعيد للعملاء بخطوات سهلة',
    description:
        'اعرض خدماتك ودع عملاءك يحجزون مواعيدهم بسهولة، مع تأكيد فوري لكل حجز.',
    category: 'خدمات',
    icon: Icons.calendar_month_rounded,
    color: Color(0xFF1D4ED8),
    features: ['مواعيد', 'خدمات', 'تأكيد'],
  ),
  AppTemplate(
    id: 'gallery',
    name: 'معرض الصور',
    tagline: 'ألبوم أنيق لعرض أعمالك',
    description:
        'اعرض صورك وأعمالك في ألبومات مرتبة، وشاركها مع من تحب بضغطة واحدة.',
    category: 'إبداعي',
    icon: Icons.photo_library_rounded,
    color: Color(0xFFBE123C),
    features: ['صور', 'ألبومات', 'مشاركة'],
  ),
  AppTemplate(
    id: 'recipes',
    name: 'وصفات الطعام',
    tagline: 'وصفات مرتبة مع خطوات التحضير',
    description:
        'اجمع وصفاتك المفضلة في مكان واحد، مصنفة حسب النوع مع خطوات تحضير واضحة.',
    category: 'شخصي',
    icon: Icons.restaurant_menu_rounded,
    color: Color(0xFFC2410C),
    features: ['وصفات', 'تصنيفات', 'حفظ'],
  ),
];
