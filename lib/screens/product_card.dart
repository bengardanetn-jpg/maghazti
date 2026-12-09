import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import 'cart_service.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final Function(String? imageUrl) onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  static final Map<String, String?> _imageCache = {};
  static int _activeRequests = 0;
  String? _realImageUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRealProductImage();
  }

  @override
  void didUpdateWidget(covariant ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _fetchRealProductImage();
    }
  }

  Future<void> _fetchRealProductImage() async {
    final cacheKey = widget.product.nameFr;

    if (_imageCache.containsKey(cacheKey)) {
      if (mounted) {
        setState(() {
          _realImageUrl = _imageCache[cacheKey];
          _isLoading = false;
        });
      }
      return;
    }

    if (mounted) setState(() => _isLoading = true);

    while (_activeRequests >= 2) {
      await Future.delayed(const Duration(milliseconds: 180));
      if (!mounted) return;
    }

    _activeRequests++;
    String? foundUrl;

    try {
      final words = widget.product.nameFr
          .replaceAll(RegExp(r'#\d+|\d+'), '')
          .trim()
          .split(RegExp(r'\s+'))
          .where((w) => w.length > 2)
          .toList();

      final queries = <String>[
        if (words.length >= 2) '${words.first} ${words.last}',
        if (words.isNotEmpty) words.last,
      ];

      for (final q in queries) {
        try {
          final uri = Uri.https('tn.openfoodfacts.org', 'cgi/search.pl', {
            'search_terms': q,
            'search_simple': '1',
            'action': 'process',
            'json': '1',
            'page_size': '5',
            'fields': 'image_front_small_url,image_url',
          });

          final response =
              await http.get(uri).timeout(const Duration(seconds: 7));

          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            final List products = data['products'] ?? [];

            for (var item in products) {
              final url = item['image_front_small_url'] ?? item['image_url'];
              if (url != null && url.toString().startsWith('http')) {
                foundUrl = url.toString();
                break;
              }
            }
          }
        } catch (_) {}

        if (foundUrl != null) break;
      }
    } finally {
      _activeRequests--;
    }

    _imageCache[cacheKey] = foundUrl;
    if (mounted) {
      setState(() {
        _realImageUrl = foundUrl;
        _isLoading = false;
      });
    }
  }
  Widget _buildFallback() {
    return Container(
      color: Colors.teal.shade50,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.product.category == 'كهرومنزلية'
                  ? Icons.kitchen_outlined
                  : Icons.shopping_basket_outlined,
              size: 36,
              color: Colors.teal,
            ),
            const SizedBox(height: 4),
            Text(
              widget.product.subCategory,
              style: TextStyle(fontSize: 11, color: Colors.teal.shade700),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onTap(_realImageUrl),
      child: Card(
        elevation: 3,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                padding: const EdgeInsets.all(6),
                child: _isLoading
                    ? const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.teal,
                          ),
                        ),
                      )
                    : (_realImageUrl != null
                        ? Image.network(
                            _realImageUrl!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildFallback(),
                          )
                        : _buildFallback()),
              ),
            ),
            const Divider(height: 1, thickness: 0.5),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.nameAr,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.product.nameFr,
                    style: TextStyle(color: Colors.grey[600], fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${widget.product.price.toStringAsFixed(3)} د.ت',
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          CartService.addToCart(widget.product,
                              imageUrl: _realImageUrl);
                          ScaffoldMessenger.of(context).hideCurrentSnackBar();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'تمت إضافة "${widget.product.nameAr}" للقفة 🛒'),
                              backgroundColor: Colors.teal,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.teal,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.add_shopping_cart,
                                  size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                'للقفة',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
