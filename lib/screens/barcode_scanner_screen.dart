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
  final TextEditingController _manualBarcodeController =
      TextEditingController();

  Future<void> _handleBarcode(String barcode) async {
    if (_isProcessing || barcode.trim().isEmpty) return;
    setState(() => _isProcessing = true);

    final code = barcode.trim();

    try {
      // 1. نبحثو على الباركود في قاعدة بيانات Open Food Facts تونس والعالم
      final uri = Uri.https(
        'tn.openfoodfacts.org',
        'api/v2/product/$code.json',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1 && data['product'] != null) {
          final p = data['product'];
          final nameAr = (p['product_name_ar'] ??
                  p['product_name'] ??
                  p['generic_name'] ??
                  'منتج ممسوح بالباركود')
              .toString();
          final nameFr = (p['product_name_fr'] ??
                  p['product_name'] ??
                  p['brands'] ??
                  code)
              .toString();
          final brand = (p['brands'] ?? 'ماركة تونسية / عالمية').toString();
          final imageUrl =
              (p['image_front_url'] ?? p['image_url'])?.toString();

          final scannedProduct = Product(
            id: code,
            nameAr: nameAr,
            nameFr: nameFr,
            category: 'غذائية',
            subCategory: brand.split(',').first.trim(),
            price: 2.500,
            description: 'باركود: $code • الماركة: $brand',
            images: imageUrl != null ? [imageUrl] : [],
          );

          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(
                product: scannedProduct,
                initialImageUrl: imageUrl,
              ),
            ),
          );
          return;
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('لم يتم العثور على منتج للباركود: $code'),
          backgroundColor: Colors.orange.shade800,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تأكد من اتصالك بالإنترنت وحاول مرة أخرى'),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) setState(() => _isProcessing = false);
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مسح الباركود بالكاميرا 📷'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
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
                      onDetect: (capture) {
                        final barcodes = capture.barcodes;
                        if (barcodes.isNotEmpty &&
                            barcodes.first.rawValue != null) {
                          _handleBarcode(barcodes.first.rawValue!);
                        }
                      },
                    ),
                    Container(
                      width: 260,
                      height: 160,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.tealAccent, width: 3),
                        borderRadius: BorderRadius.circular(16),
                      ),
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
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.qr_code_2,
                            size: 54, color: Colors.teal),
                        const SizedBox(height: 8),
                        const Text(
                          'أو أدخل رقم الباركود يدوياً للتجربة',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _manualBarcodeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: 'مثال: 6194001400018 أو 3017620422003',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            suffixIcon: IconButton(
                              icon:
                                  const Icon(Icons.search, color: Colors.teal),
                              onPressed: () => _handleBarcode(
                                  _manualBarcodeController.text),
                            ),
                          ),
                          onSubmitted: _handleBarcode,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isProcessing
                                ? null
                                : () => _handleBarcode(
                                    _manualBarcodeController.text),
                            icon: const Icon(Icons.check_circle_outline),
                            label: Text(_isProcessing
                                ? 'جاري البحث...'
                                : 'بحث بالباركود'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
