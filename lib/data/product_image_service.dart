import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductImageService {
  static final Map<String, String?> _cache = {};
  static int _activeRequests = 0;

  static Future<String?> getImageForProduct(Product product) async {
    // 1. التحقق من وجود صورة مسجلة مسبقاً في المنتج
    if (product.images.isNotEmpty) {
      final firstImg = product.images.first.trim();
      if (firstImg.isNotEmpty) return firstImg;
    }

    // 2. التحقق من الذاكرة المؤقتة
    final cacheKey = '${product.category}_${product.nameFr}';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey];
    }

    while (_activeRequests >= 4) {
      await Future.delayed(const Duration(milliseconds: 120));
    }

    _activeRequests++;
    String? foundUrl;

    try {
      final cleanFr = product.nameFr
          .replaceAll(RegExp(r'#\d+|\d+|[-\(\)\[\]]'), ' ')
          .trim();
      final words =
          cleanFr.split(RegExp(r'\s+')).where((w) => w.length > 2).toList();

      final queries = <String>{
        if (words.length >= 2) '${words[0]} ${words[1]}',
        if (words.length >= 2) '${words.first} ${words.last}',
        if (words.isNotEmpty) words.first,
        if (product.nameAr.trim().isNotEmpty)
          product.nameAr.trim().split(' ').take(2).join(' '),
      }.toList();

      final hosts = product.category == 'كهرومنزلية'
          ? ['world.openproductsfacts.org', 'world.openfoodfacts.org']
          : [
              'tn.openfoodfacts.org',
              'world.openfoodfacts.org',
              'world.openbeautyfacts.org',
            ];

      for (final q in queries) {
        for (final host in hosts) {
          foundUrl = await _searchOpenFacts(host, q);
          if (foundUrl != null) break;
        }
        if (foundUrl != null) break;
      }
    } finally {
      _activeRequests--;
    }

    _cache[cacheKey] = foundUrl;
    return foundUrl;
  }

  static Future<String?> _searchOpenFacts(String host, String query) async {
    try {
      final uri = Uri.https(host, 'cgi/search.pl', {
        'search_terms': query,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '5',
        'fields': 'image_front_small_url,image_front_url,image_url',
      });

      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List products = data['products'] ?? [];
        for (var item in products) {
          final url = item['image_front_small_url'] ??
              item['image_front_url'] ??
              item['image_url'];
          if (url != null && url.toString().startsWith('http')) {
            return url.toString().replaceFirst('http://', 'https://');
          }
        }
      }
    } catch (_) {}
    return null;
  }
}
