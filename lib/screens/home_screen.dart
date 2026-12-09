import 'package:flutter/material.dart';
import '../models/product.dart';
import '../data/csv_loader.dart';
import '../data/store_sections.dart';
import 'home_header.dart';
import 'sections_bar.dart';
import 'products_grid.dart';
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
  String selectedSectionId = 'all';
  String selectedSubCategory = 'الكل';
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final products = await CsvLoader.loadProducts();
    if (!mounted) return;
    setState(() {
      allProducts = products;
      filteredProducts = products;
      isLoading = false;
    });
  }

  StoreSection get _currentSection =>
      storeSections.firstWhere((s) => s.id == selectedSectionId);

  List<String> get _availableSubCategories {
    final subs = allProducts
        .where((p) => _currentSection.matches(p))
        .map((p) => p.subCategory)
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
    return ['الكل', ...subs];
  }

  void _filterProducts() {
    setState(() {
      filteredProducts = allProducts.where((product) {
        final matchesSec = _currentSection.matches(product);
        final matchesSub = selectedSubCategory == 'الكل' ||
            product.subCategory == selectedSubCategory;
        final query = searchQuery.trim().toLowerCase();
        final matchesSearch = query.isEmpty ||
            product.nameAr.toLowerCase().contains(query) ||
            product.nameFr.toLowerCase().contains(query) ||
            product.subCategory.toLowerCase().contains(query) ||
            product.id.toLowerCase().contains(query);
        return matchesSec && matchesSub && matchesSearch;
      }).toList();
    });
  }

  void _resetFilters() {
    _searchController.clear();
    searchQuery = '';
    selectedSectionId = 'all';
    selectedSubCategory = 'الكل';
    _filterProducts();
  }

  void _openScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BarcodeScannerScreen(allProducts: allProducts)),
    );
  }

  void _openCart() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : SafeArea(
                child: Column(
                  children: [
                    HomeHeader(
                      searchController: _searchController,
                      searchQuery: searchQuery,
                      onSearchChanged: (v) {
                        searchQuery = v;
                        _filterProducts();
                      },
                      onClearSearch: () {
                        _searchController.clear();
                        searchQuery = '';
                        _filterProducts();
                      },
                      onOpenScanner: _openScanner,
                      onOpenCart: _openCart,
                    ),
                    SectionsBar(
                      selectedSectionId: selectedSectionId,
                      subCategories: _availableSubCategories,
                      selectedSubCategory: selectedSubCategory,
                      onSectionSelected: (id) {
                        selectedSectionId = id;
                        selectedSubCategory = 'الكل';
                        _filterProducts();
                      },
                      onSubCategorySelected: (sub) {
                        selectedSubCategory = sub;
                        _filterProducts();
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'قسم: ${_currentSection.title} (${filteredProducts.length} سلعة)',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          if (selectedSectionId != 'all' || selectedSubCategory != 'الكل' || searchQuery.isNotEmpty)
                            GestureDetector(
                              onTap: _resetFilters,
                              child: Text('عرض الكل',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.teal.shade700)),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ProductsGrid(
                        products: filteredProducts,
                        onReset: _resetFilters,
                        onScan: _openScanner,
                      ),
                    ),
                  ],
                ),
              ),
        floatingActionButton: ValueListenableBuilder(
          valueListenable: CartService.itemsNotifier,
          builder: (context, items, _) {
            final count = CartService.totalItemsCount;
            if (count == 0) return const SizedBox.shrink();
            return FloatingActionButton.extended(
              onPressed: _openCart,
              backgroundColor: Colors.teal.shade800,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.shopping_cart_checkout_rounded),
              label: Text('عرض القفة ($count)', style: const TextStyle(fontWeight: FontWeight.bold)),
            );
          },
        ),
      ),
    );
  }
}
