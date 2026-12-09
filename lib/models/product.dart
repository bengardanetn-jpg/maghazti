class Product {
  final String id;
  final String nameAr;
  final String nameFr;
  final String category; // 'غذائية' أو 'كهرومنزلية'
  final String subCategory; // معلبات، ثلاجات، إلخ
  final double price; // السعر بالدينار التونسي
  final List<String> sizes; // الأحجام أو الأوزان المتوفرة
  final List<String> colors; // الألوان المتوفرة
  final List<String> images; // روابط الصور الحقيقية
  final String description;

  const Product({
    required this.id,
    required this.nameAr,
    required this.nameFr,
    required this.category,
    required this.subCategory,
    required this.price,
    required this.sizes,
    required this.colors,
    required this.images,
    required this.description,
  });
}
