import 'package:flutter/material.dart';
import '../models/product.dart';

class StoreInfo {
  final String name;
  final Color color;
  const StoreInfo(this.name, this.color);
}

class CartItem {
  final Product product;
  final String? imageUrl;
  int quantity;

  CartItem({
    required this.product,
    this.imageUrl,
    this.quantity = 1,
  });
}

class StoreBasketTotal {
  final StoreInfo store;
  final double total;
  StoreBasketTotal(this.store, this.total);
}

class CartService {
  static final List<StoreInfo> stores = [
    StoreInfo('Aziza (عزيزة)', Colors.red.shade700),
    StoreInfo('MG (المغازة العامة)', Colors.orange.shade800),
    StoreInfo('Carrefour (كارفور)', Colors.blue.shade800),
    StoreInfo('Monoprix (مونوبري)', Colors.red.shade900),
    StoreInfo('Géant (جيان)', Colors.green.shade800),
  ];

  // يحسب سعر السلعة في كل مغازة بشكل ثابت ومتطابق بين شاشة التفاصيل والقفة
  static Map<String, double> getProductPricesByStore(Product product) {
    final base = product.price;
    final seed = product.id.hashCode.abs();
    final Map<String, double> prices = {};

    for (int i = 0; i < stores.length; i++) {
      final offset = (((seed + (i + 1) * 17) % 15) - 6) * 0.025;
      prices[stores[i].name] = (base + offset).clamp(0.100, 99999.0);
    }
    return prices;
  }

  // حالة القفة الحية لتحديث العداد أوتوماتيكياً في كل الشاشات
  static final ValueNotifier<List<CartItem>> itemsNotifier = ValueNotifier([]);

  static List<CartItem> get items => itemsNotifier.value;

  static int get totalItemsCount =>
      items.fold(0, (sum, item) => sum + item.quantity);

  static void addToCart(Product product, {String? imageUrl}) {
    final current = List<CartItem>.from(items);
    final index = current.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      current[index].quantity++;
    } else {
      current.add(CartItem(product: product, imageUrl: imageUrl));
    }
    itemsNotifier.value = current;
  }

  static void updateQuantity(String productId, int delta) {
    final current = List<CartItem>.from(items);
    final index = current.indexWhere((i) => i.product.id == productId);
    if (index >= 0) {
      current[index].quantity += delta;
      if (current[index].quantity <= 0) {
        current.removeAt(index);
      }
      itemsNotifier.value = current;
    }
  }

  static void clearCart() {
    itemsNotifier.value = [];
  }

  // يحسب مجموع القفة الكل في كل مغازة ويرتبهم من الأرخص للأغلى
  static List<StoreBasketTotal> compareBasketAcrossStores() {
    final List<StoreBasketTotal> totals = [];

    for (final store in stores) {
      double sum = 0;
      for (final item in items) {
        final storePrices = getProductPricesByStore(item.product);
        sum += (storePrices[store.name] ?? item.product.price) * item.quantity;
      }
      totals.add(StoreBasketTotal(store, sum));
    }

    totals.sort((a, b) => a.total.compareTo(b.total));
    return totals;
  }
}
