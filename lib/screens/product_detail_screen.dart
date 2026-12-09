import 'package:flutter/material.dart';
import '../models/product.dart';
import 'cart_service.dart';

class StorePrice {
  final String storeName;
  final Color brandColor;
  double price;
  final String lastUpdated;

  StorePrice({
    required this.storeName,
    required this.brandColor,
    required this.price,
    this.lastUpdated = 'اليوم',
  });
}

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String? initialImageUrl;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.initialImageUrl,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late List<StorePrice> _storePrices;

  @override
  void initState() {
    super.initState();
    _initStorePrices();
  }

  void _initStorePrices() {
    final pricesMap = CartService.getProductPricesByStore(widget.product);
    _storePrices = CartService.stores.map((store) {
      return StorePrice(
        storeName: store.name,
        brandColor: store.color,
        price: pricesMap[store.name] ?? widget.product.price,
      );
    }).toList();

    _sortPrices();
  }

  void _sortPrices() {
    _storePrices.sort((a, b) => a.price.compareTo(b.price));
  }

  void _showAddPriceDialog() {
    String selectedStore = _storePrices.first.storeName;
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('تحديث أو إضافة سعر مغازة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedStore,
                decoration: const InputDecoration(
                  labelText: 'اختر المغازة',
                  border: OutlineInputBorder(),
                ),
                items: _storePrices
                    .map((s) => DropdownMenuItem(
                          value: s.storeName,
                          child: Text(s.storeName),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) selectedStore = val;
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'السعر الجديد (د.ت)',
                  hintText: 'مثال: 2.450',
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
                final newPrice = double.tryParse(
                    priceController.text.replaceAll(',', '.').trim());
                if (newPrice != null && newPrice > 0) {
                  setState(() {
                    final target = _storePrices
                        .firstWhere((s) => s.storeName == selectedStore);
                    target.price = newPrice;
                    _sortPrices();
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم تحديث السعر بنجاح!'),
                      backgroundColor: Colors.teal,
                    ),
                  );
                }
              },
              child: const Text('حفظ السعر',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final cheapestPrice = _storePrices.first.price;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(widget.product.nameAr),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 190,
                            child: widget.initialImageUrl != null
                                ? Image.network(
                                    widget.initialImageUrl!,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Icon(
                                      Icons.shopping_basket_outlined,
                                      size: 80,
                                      color: Colors.teal.shade300,
                                    ),
                                  )
                                : Icon(
                                    widget.product.category == 'كهرومنزلية'
                                        ? Icons.kitchen_outlined
                                        : Icons.shopping_basket_outlined,
                                    size: 80,
                                    color: Colors.teal.shade300,
                                  ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.product.nameAr,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.product.nameFr,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.product.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[800],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              Chip(
                                label: Text(widget.product.category),
                                backgroundColor: Colors.teal.shade50,
                              ),
                              Chip(
                                label: Text(widget.product.subCategory),
                                backgroundColor: Colors.teal.shade50,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              CartService.addToCart(widget.product,
                                  imageUrl: widget.initialImageUrl);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'تمت إضافة "${widget.product.nameAr}" للقفة 🛒'),
                                  backgroundColor: Colors.teal,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add_shopping_cart),
                            label: const Text('أضف لقفة المشتريات'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'مقارنة الأسعار في المغازات التونسية',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _showAddPriceDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('أضف سعر'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(_storePrices.length, (index) {
                    final item = _storePrices[index];
                    final isCheapest = index == 0;
                    final diff = item.price - cheapestPrice;

                    return Card(
                      color: isCheapest ? Colors.teal.shade50 : Colors.white,
                      elevation: isCheapest ? 3 : 1,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isCheapest ? Colors.teal : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: item.brandColor,
                          foregroundColor: Colors.white,
                          child: Text(
                            item.storeName.substring(0, 2),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              item.storeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            if (isCheapest) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.teal,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'أرخص سعر 🏆',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          isCheapest
                              ? 'أفضل عرض متوفر حالياً • آخر تحديث: ${item.lastUpdated}'
                              : 'أغلى بـ ${diff.toStringAsFixed(3)} د.ت • آخر تحديث: ${item.lastUpdated}',
                          style: TextStyle(
                            color: isCheapest
                                ? Colors.teal.shade800
                                : Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        trailing: Text(
                          '${item.price.toStringAsFixed(3)} د.ت',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isCheapest
                                ? Colors.teal.shade900
                                : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
