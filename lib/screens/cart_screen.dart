import 'package:flutter/material.dart';
import 'cart_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text(
            'قفة المشتريات الذكية 🛒',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'إفراغ القفة',
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                CartService.clearCart();
              },
            ),
          ],
        ),
        body: ValueListenableBuilder(
          valueListenable: CartService.itemsNotifier,
          builder: (context, items, _) {
            if (items.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_basket_outlined,
                        size: 80, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'قفتك مازالت فارغة!',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'اضغط على "+ للقفة" في أي سلعة باش نقارنلك مجموع قضيتك بين المغازات',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            final basketComparison = CartService.compareBasketAcrossStores();
            final cheapestTotal = basketComparison.first.total;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 850),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        color: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.leaderboard, color: Colors.teal),
                                  SizedBox(width: 8),
                                  Text(
                                    'أنهي مغازة تطلعلك أرخص في الجملة؟',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...List.generate(basketComparison.length, (i) {
                                final entry = basketComparison[i];
                                final isBest = i == 0;
                                final diff = entry.total - cheapestTotal;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isBest
                                        ? Colors.teal.shade50
                                        : Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isBest
                                          ? Colors.teal
                                          : Colors.grey.shade300,
                                      width: isBest ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: entry.store.color,
                                        foregroundColor: Colors.white,
                                        child: Text(
                                          entry.store.name.substring(0, 2),
                                          style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  entry.store.name,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15),
                                                ),
                                                if (isBest) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: Colors.teal,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: const Text(
                                                      'أرخص قفة 🏆',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            Text(
                                              isBest
                                                  ? 'توفّر معاك أكبر مبلغ لقضيتك الكل!'
                                                  : 'تزيد عليك بـ ${diff.toStringAsFixed(3)} د.ت',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: isBest
                                                    ? Colors.teal.shade800
                                                    : Colors.grey.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${entry.total.toStringAsFixed(3)} د.ت',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: isBest
                                              ? Colors.teal.shade900
                                              : Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'السلع المختارة (${CartService.totalItemsCount} قطعة)',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...items.map((item) {
                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: SizedBox(
                              width: 48,
                              height: 48,
                              child: item.imageUrl != null
                                  ? Image.network(item.imageUrl!,
                                      fit: BoxFit.contain)
                                  : const Icon(Icons.shopping_basket_outlined,
                                      color: Colors.teal),
                            ),
                            title: Text(
                              item.product.nameAr,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'السعر المرجعي: ${item.product.price.toStringAsFixed(3)} د.ت',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline,
                                      color: Colors.red),
                                  onPressed: () => CartService.updateQuantity(
                                      item.product.id, -1),
                                ),
                                Text(
                                  '${item.quantity}',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline,
                                      color: Colors.teal),
                                  onPressed: () => CartService.updateQuantity(
                                      item.product.id, 1),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
