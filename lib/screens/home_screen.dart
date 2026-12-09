import 'package:flutter/material.dart';
import '../models/product.dart';
import '../data/csv_loader.dart';
import 'product_card.dart';
import 'product_detail_screen.dart';
import 'cart_service.dart';
import 'cart_screen.dart';
import 'barcode_scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> allProducts = [];
  List<Product> filteredProducts = [];
  bool isLoading = true;
  String selectedCategory = 'الكل';
  String selectedSubCategory = 'الكل';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final products = await CsvLoader.loadProducts();
    setState(() {
      allProducts = products;
      filteredProducts = products;
      isLoading = false;
    });
  }

  List<String> get _availableSubCategories {
    final subs = allProducts
        .where((p) =>
            selectedCategory == 'الكل' || p.category == selectedCategory)
        .map((p) => p.subCategory)
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    return ['الكل', ...subs];
  }

  void _filterProducts() {
    setState(() {
      filteredProducts = allProducts.where((product) {
        final matchesCategory =
            selectedCategory == 'الكل' || product.category == selectedCategory;
        final matchesSubCategory = selectedSubCategory == 'الكل' ||
            product.subCategory == selectedSubCategory;
        final query = searchQuery.toLowerCase();
        final matchesSearch = query.isEmpty ||
            product.nameAr.toLowerCase().contains(query) ||
            product.nameFr.toLowerCase().contains(query) ||
            product.subCategory.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query);
        return matchesCategory && matchesSubCategory && matchesSearch;
      }).toList();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: Text(
            'مغازتي 🇹🇳 (${filteredProducts.length} سلعة)',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 2,
          actions: [
            ValueListenableBuilder(
              valueListenable: CartService.itemsNotifier,
              builder: (context, items, _) {
                final count = CartService.totalItemsCount;
                return Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: IconButton(
                    tooltip: 'قفة المشتريات ومقارنة الجملة',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartScreen()),
                      );
                    },
                    icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      backgroundColor: Colors.orange.shade800,
                      child: const Icon(Icons.shopping_cart, size: 28),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: TextField(
                      onChanged: (value) {
                        searchQuery = value;
                        _filterProducts();
                      },
                      decoration: InputDecoration(
                        hintText:
                            'ابحث في 20,000 سلعة (سيكام، ثلاجة، زيت، غسالة...)',
                        prefixIcon: const Icon(Icons.search, color: Colors.teal),suffixIcon: IconButton                        suffixIcon: IconButton(
                          tooltip: 'مسح الباركود بالكاميرا',
                          icon: const Icon(Icons.qr_code_scanner,
                              color: Colors.teal),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BarcodeScannerScreen(
                                    allProducts: allProducts),
                              ),
                            );
                          },
                        ),

                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 0, horizontal: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Wrap(
                      spacing: 10,
                      alignment: WrapAlignment.center,
                      children: ['الكل', 'غذائية', 'كهرومنزلية'].map((category) {
                        final isSelected = selectedCategory == category;
                        return ChoiceChip(
                          label: Text(
                            category,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: Colors.teal,
                          backgroundColor: Colors.white,
                          checkmarkColor: Colors.white,
                          onSelected: (_) {
                            selectedCategory = category;
                            selectedSubCategory = 'الكل';
                            _filterProducts();
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _availableSubCategories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final sub = _availableSubCategories[index];
                        final isSelected = selectedSubCategory == sub;
                        return FilterChip(
                          label: Text(
                            sub,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Colors.teal.shade900
                                  : Colors.black87,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: Colors.teal.shade100,
                          backgroundColor: Colors.white,
                          checkmarkColor: Colors.teal.shade900,
                          onSelected: (_) {
                            selectedSubCategory = sub;
                            _filterProducts();
                          },
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: filteredProducts.isEmpty
                        ? const Center(
                            child: Text(
                              'لا توجد سلع مطابقة لبحثك',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 260,
                              mainAxisExtent: 270,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final product = filteredProducts[index];
                              return ProductCard(
                                product: product,
                                onTap: (imageUrl) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                        product: product,
                                        initialImageUrl: imageUrl,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
