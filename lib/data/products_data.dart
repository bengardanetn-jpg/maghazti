import '../models/product.dart';

const List<Product> tunisianProducts = [
  Product(
    id: '1',
    nameAr: 'طماطم معلبة سيكام',
    nameFr: 'Double Concentré de Tomates Sicam',
    category: 'غذائية',
    subCategory: 'معلبات',
    price: 4.350,
    sizes: ['400 غرام', '800 غرام'],
    colors: ['أحمر'],
    images: [
      'https://placehold.co',
      'https://placehold.co',
    ],
    description: 'معجون طماطم مضاعف التركيز من إنتاج تونسي عالي الجودة، مثالي للطبخ اليومي.',
  ),
  Product(
    id: '2',
    nameAr: 'ثلاجة سامسنج نوفروست',
    nameFr: 'Réfrigérateur Samsung NoFrost',
    category: 'كهرومنزلية',
    subCategory: 'ثلاجات',
    price: 1850.000,
    sizes: ['340 لتر', '410 لتر'],
    colors: ['فضي (Inox)', 'أسود', 'أبيض'],
    images: [
      'https://placehold.co',
      'https://placehold.co',
    ],
    description: 'ثلاجة اقتصادية في استهلاك الطاقة بتقنية التبريد الجاف NoFrost مع ضمان لمدة سنتين.',
  ),
  Product(
    id: '3',
    nameAr: 'زيت زيتون بكر ممتاز',
    nameFr: 'Huile d\'Olive Extra Vierge',
    category: 'غذائية',
    subCategory: 'زيوت',
    price: 22.500,
    sizes: ['1 لتر', '2 لتر', '5 لتر'],
    colors: ['ذهبي'],
    images: [
      'https://placehold.co',
    ],
    description: 'زيت زيتون تونسي طبيعي معصور على البارد بنسبة حموضة منخفضة جداً.',
  ),
  Product(
    id: '4',
    nameAr: 'غسالة ملابس إل جي',
    nameFr: 'Machine à laver LG Direct Drive',
    category: 'كهرومنزلية',
    subCategory: 'غسالات',
    price: 1420.000,
    sizes: ['7 كغ', '8 كغ', '9 كغ'],
    colors: ['أبيض', 'رمادي'],
    images: [
      'https://placehold.co',
    ],
    description: 'غسالة أوتوماتيكية بمحرك هادئ وموفر للماء والكهرباء مع برامج غسيل متعددة.',
  ),
];
