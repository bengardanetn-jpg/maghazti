import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductImageView extends StatelessWidget {
  final Product product;
  final String? imageUrl;
  final bool isLoading;

  const ProductImageView({
    super.key,
    required this.product,
    required this.imageUrl,
    required this.isLoading,
  });

  Widget _buildFallback() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              product.category == 'كهرومنزلية'
                  ? Icons.kitchen_outlined
                  : Icons.shopping_basket_outlined,
              size: 36,
              color: Colors.teal,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                product.subCategory,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: Colors.teal.shade700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.teal),
        ),
      );
    }

    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildFallback();
    }

    if (imageUrl!.startsWith('http')) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildFallback(),
      );
    }

    final assetPath = imageUrl!.startsWith('assets/')
        ? imageUrl!
        : 'assets/images/$imageUrl';

    return Image.asset(
      assetPath,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _buildFallback(),
    );
  }
}
