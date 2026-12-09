import 'package:flutter/services.dart' show rootBundle;
import '../models/product.dart';

class CsvLoader {
  static String _proxyOffImage(String offPath) {
    final offHost = ['images', 'openfoodfacts', 'org'].join('.');
    final rawUrl = Uri.https(offHost, offPath).toString();
    return Uri.https('wsrv.nl', '', {
      'url': rawUrl,
      'w': '500',
      'h': '500',
      'fit': 'contain',
      'bg': 'white',
    }).toString();
  }

  static String _getAutoImageUrl(
    String id,
    String nameFr,
    String subCategory,
    String category,
  ) {
    final text = '$nameFr $subCategory $category'.toLowerCase();

    // صور باكوات وعلب حقيقية من Open Food Facts تمر عبر wsrv.nl لتجاوز قيود المتصفح
    if (text.contains('tomate') || text.contains('sicam')) {
      return _proxyOffImage('images/products/619/400/130/0102/front_fr.14.400.jpg');
    } else if (text.contains('harissa') || text.contains('cap bon')) {
      return _proxyOffImage('images/products/619/400/020/0113/front_fr.11.400.jpg');
    } else if (text.contains('thon') || text.contains('manar')) {
      return _proxyOffImage('images/products/619/150/990/1019/front_fr.6.400.jpg');
    } else if (text.contains('couscous') || text.contains('warda')) {
      return _proxyOffImage('images/products/619/404/270/0121/front_fr.12.400.jpg');
    } else if (text.contains('spaghetti') || text.contains('pate') || text.contains('randa')) {
      return _proxyOffImage('images/products/619/401/370/0110/front_fr.9.400.jpg');
    } else if (text.contains('lait') || text.contains('delice')) {
      return _proxyOffImage('images/products/619/151/250/0018/front_fr.18.400.jpg');
    } else if (text.contains('yaourt') || text.contains('vitalait')) {
      return _proxyOffImage('images/products/619/151/250/0414/front_fr.10.400.jpg');
    } else if (text.contains('fromage') || text.contains('president')) {
      return _proxyOffImage('images/products/322/802/117/0039/front_fr.45.400.jpg');
    } else if (text.contains('eau') || text.contains('safia')) {
      return _proxyOffImage('images/products/619/400/370/0014/front_fr.16.400.jpg');
    } else if (text.contains('boga')) {
      return _proxyOffImage('images/products/619/150/690/0015/front_fr.15.400.jpg');
    } else if (text.contains('cafe') || text.contains('ben yedder')) {
      return _proxyOffImage('images/products/619/400/740/0016/front_fr.8.400.jpg');
    }

    // باقي السلع من Unsplash
    final host = ['images', 'unsplash', 'com'].join('.');
    String photoId = 'photo-1542838132-92c53300491e';

    if (text.contains('olive')) {
      photoId = 'photo-1474979266404-7eaacbcd87c5';
    } else if (text.contains('huile')) {
      photoId = 'photo-1620706857370-e1b9770e8bb1';
    } else if (text.contains('beurre')) {
      photoId = 'photo-1589985270826-4b7bb135bc9d';
    } else if (text.contains('chocolat') ||
        text.contains('biscuit') ||
        text.contains('said') ||
        text.contains('halva') ||
        text.contains('chamia') ||
        subCategory.contains('حلويات')) {
      photoId = 'photo-1558961363-fa8fdf82db35';
    } else if (text.contains('sucre')) {
      photoId = 'photo-1622484212850-eb596d769edc';
    } else if (text.contains('farine') || text.contains('semoule')) {
      photoId = 'photo-1509440159596-0249088772ff';
    } else if (text.contains('jus') || text.contains('boisson')) {
      photoId = 'photo-1613478223719-2ab802602423';
    } else if (text.contains('refrigerateur') || text.contains('frigo')) {
      photoId = 'photo-1571175443880-49e1d25b2bc5';
    } else if (text.contains('lave') || text.contains('machine')) {
      photoId = 'photo-1626806787461-102c1bfaaea1';
    } else if (text.contains('tele') || text.contains('tv')) {
      photoId = 'photo-1593784991095-a205069470b6';
    } else if (text.contains('climatiseur')) {
      photoId = 'photo-1614631446501-abcf76949eca';
    } else if (text.contains('micro') || text.contains('four')) {
      photoId = 'photo-1585659722983-3a675dabf23d';
    } else if (category.contains('كهرومنزلية')) {
      photoId = 'photo-1556911220-bff31c812dba';
    }

    return Uri.https(host, photoId, {
      'auto': 'format',
      'fit': 'crop',
      'w': '600',
      'q': '85',
    }).toString();
  }

  static Future<List<Product>> loadProducts() async {
    final rawData = await rootBundle.loadString('assets/products.csv');
    final lines = rawData.split('\n');
    final List<Product> products = [];

    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final cols = line.split(',');
      if (cols.length >= 10) {
        final id = cols[0].trim();
        final nameAr = cols[1].trim();
        final nameFr = cols[2].trim();
        final category = cols[3].trim();
        final subCategory = cols[4].trim();
        final imageUrl = _getAutoImageUrl(id, nameFr, subCategory, category);

        products.add(
          Product(
            id: id,
            nameAr: nameAr,
            nameFr: nameFr,
            category: category,
            subCategory: subCategory,
            price: double.tryParse(cols[5].trim()) ?? 0.0,
            sizes: cols[6].trim().split('|'),
            colors: cols[7].trim().split('|'),
            images: [imageUrl],
            description: cols.sublist(9).join(',').trim(),
          ),
        );
      }
    }

    return products;
  }
}
