
import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';

class ProductsGrid extends StatelessWidget {
  final List<Product> products;
  final VoidCallback onReset;
  final VoidCallback onScan;

  const ProductsGrid({
    super.key,
    required this.products,
    required this.onReset,
    required this.onScan,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('لا توجد سلع في هذا القسم حالياً', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              children: [
                OutlinedButton.icon(onPressed: onReset, icon: const Icon(Icons.refresh), label: const Text('عرض الكل')),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  onPressed: onScan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('مسح الباركود'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          onTap: (_) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            );
          },
        );
      },
    );
  }
}
