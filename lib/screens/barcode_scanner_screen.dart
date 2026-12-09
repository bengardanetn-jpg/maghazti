import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class BarcodeScannerScreen extends StatefulWidget {
  final List<Product> allProducts;

  const BarcodeScannerScreen({super.key, required this.allProducts});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  bool _isProcessing = false;
  final TextEditingController _controller = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.all],
  );

  @override
  void dispose() {
    _controller.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>?> _fetchFromOpenFacts(String host, String code) async {
    try {
      final uri = Uri.https(host, 'api/v2/product/$code.json');
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1 && data['product'] != null) {
          return data['product'] as Map<String, dynamic>;
        }
      }
    } catch (_) {}
    return null;
  }

  void _openProduct(Product product, [String? imageUrl]) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          initialImageUrl: imageUrl,
        ),
      ),
    );
  }

  Future<void> _showCreateProductDialog(String code) async {
    final nameController = TextEditingController(
      text: code.startsWith('619') ? 'منتج تونسي ($code)' : 'منتج ($code)',
    );
    final priceController = TextEditingController(text: '2.500');

    final created = await showDialog<Product>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('باركود جديد غير مسجل'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('الرمز: $code', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم المنتج',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'السعر (د.ت)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              onPressed: () {
                final name = nameController.text.trim().isEmpty
                    ? 'منتج ($code)'
                    : nameController.text.trim();
                final price = double.tryParse(priceController.text.replaceAll(',', '.')) ?? 2.500;
                Navigator.pop(
                  ctx,
                  Product(
                    id: code,
                    nameAr: name,
                    nameFr: name,
                    category: 'غذائية',
                    subCategory: code.startsWith('619') ? 'منتج تونسي' : 'أخرى',
                    price: price,
                    description: 'باركود: $code',
                    images: [],
                    sizes: [],
                    colors: [],
                  ),
                );
              },
              child: const Text('فتح وإضافة للقفة', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );

    if (created != null) {
      _openProduct(created);
    } else if (mounted) {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _handleBarcode(String barcode) async {
    final code = barcode.trim();
    if (_isProcessing || code.isEmpty) return;
    setState(() => _isProcessing = true);

    // 1. البحث أولاً في قائمة منتجات التطبيق المحلية (20,000 سلعة)
    for (final item in widget.allProducts) {
      if (item.id.trim() == code || item.description.contains(code)) {
        _openProduct(item, item.images.isNotEmpty ? item.images.first : null);
        return;
      }
    }

    // 2. البحث في قواعد البيانات العالمية (الغذائية ثم مواد التجميل والتنظيف)
    final p = await _fetchFromOpenFacts('world.openfoodfacts.org', code) ??
        await _fetchFromOpenFacts('world.openbeautyfacts.org', code);

    if (p != null) {
      final nameAr = (p['product_name_ar'] ??
              p['product_name_fr'] ??
              p['product_name'] ??
              'منتج ممسوح بالباركود')
          .toString();
      final nameFr =
          (p['product_name_fr'] ?? p['product_name'] ?? code).toString();
      final brand = (p['brands'] ?? (code.startsWith('619') ? 'ماركة تونسية' : 'عام')).toString();
      final imageUrl = (p['image_front_url'] ?? p['image_url'])?.toString();

      final product = Product(
        id: code,
        nameAr: nameAr,
        nameFr: nameFr,
        category: 'غذائية',
        subCategory: brand.split(',').first.trim(),
        price: 2.500,
        description: 'باركود: $code',
        images: imageUrl != null ? [imageUrl] : [],
        sizes: [],
        colors: [],
      );

      _openProduct(product, imageUrl);
      return;
    }

    // 3. إذا لم يوجد في أي قاعدة، افتح نافذة سريعة لتسميته وتسعيره فوراً
    if (mounted) {
      await _showCreateProductDialog(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مسح الباركود 📷'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          actions: [
            if (!kIsWeb)
              IconButton(
                icon: const Icon(Icons.flash_on),
                tooltip: 'الفلاش',
                onPressed: () => _scannerController.toggleTorch(),
              ),
          ],
        ),
        body: Column(
          children: [
            if (!kIsWeb)
              Expanded(
                flex: 3,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    MobileScanner(
                      controller: _scannerController,
                      onDetect: (capture) {
                        final code = capture.barcodes.firstOrNull?.rawValue;
                        if (code != null) _handleBarcode(code);
                      },
                    ),
                    if (_isProcessing)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        labelText: 'أدخل رقم الباركود أو الرمز يدوياً',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: _handleBarcode,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                      ),
                      onPressed: _isProcessing
                          ? null
                          : () => _handleBarcode(_controller.text),
                      child: const Text(
                        'بحث بالباركود',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
