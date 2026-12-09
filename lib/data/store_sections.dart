import 'package:flutter/material.dart';
import '../models/product.dart';

class StoreSection {
  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final List<String> keywords;

  const StoreSection({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.keywords,
  });

  bool matches(Product product) {
    if (id == 'all') return true;
    final text =
        '${product.category} ${product.subCategory} ${product.nameAr}'.toLowerCase();
    return keywords.any((kw) => text.contains(kw.toLowerCase()));
  }
}

const List<StoreSection> storeSections = [
  StoreSection(
    id: 'all',
    title: 'الكل',
    icon: Icons.grid_view_rounded,
    color: Colors.teal,
    keywords: [],
  ),
  StoreSection(
    id: 'food',
    title: 'مواد غذائية',
    icon: Icons.shopping_bag_rounded,
    color: Color(0xFF2E7D32),
    keywords: [
      'غذائية', 'مواد أساسية', 'عجائن', 'زيوت', 'معلبات', 'قهوة', 'سكر', 'طماطم', 'كسكسي', 'مقرونة'
    ],
  ),
  StoreSection(
    id: 'dairy',
    title: 'ألبان وأجبان',
    icon: Icons.egg_alt_rounded,
    color: Color(0xFF0277BD),
    keywords: ['ألبان', 'حليب', 'ياغورت', 'جبن', 'زبدة', 'رايب'],
  ),
  StoreSection(
    id: 'drinks',
    title: 'مشروبات وعصائر',
    icon: Icons.local_drink_rounded,
    color: Color(0xFFEF6C00),
    keywords: ['مشروبات', 'ماء', 'عصير', 'قازوز', 'شاي', 'قهوة'],
  ),
  StoreSection(
    id: 'sweets',
    title: 'حلويات وبسكويت',
    icon: Icons.cookie_rounded,
    color: Color(0xFFAD1457),
    keywords: ['حلويات', 'بسكويت', 'شوكو', 'شامية', 'حلوى', 'كيك'],
  ),
  StoreSection(
    id: 'cleaning',
    title: 'تنظيف وعناية',
    icon: Icons.cleaning_services_rounded,
    color: Color(0xFF00838F),
    keywords: ['تنظيف', 'صابون', 'جافيل', 'غسيل', 'شامبو', 'مناديل'],
  ),
  StoreSection(
    id: 'appliances',
    title: 'كهرومنزلية',
    icon: Icons.kitchen_rounded,
    color: Color(0xFF4527A0),
    keywords: ['كهرومنزلية', 'ثلاجة', 'غسالة', 'تلفاز', 'مكيف', 'فرن', 'خلاط'],
  ),
];
