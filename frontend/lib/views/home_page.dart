import 'package:flutter/material.dart';
import 'package:frontend/models/category_model.dart';
import 'package:frontend/views/product/product_detail_screen.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Product>> _productsFuture;
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService().getProducts();
  }

  void _filterProducts(String query) {
    setState(() {
      _searchQuery = query;
      _filteredProducts = _allProducts
          .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _filterProductsByCategory(String categoryName) {
    setState(() {
      _searchQuery = categoryName;
      _filteredProducts = _allProducts
          .where((p) => p.category.toLowerCase() == categoryName.toLowerCase())
          .toList();
    });
  }

  Widget _buildCategoryIcon(Category category) {
    return GestureDetector(
      onTap: () => _filterProductsByCategory(category.name),
      child: SizedBox(
        width: 80,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Image.network(
                category.image,
                width: 35,
                height: 35,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryIconManual({
    required String name,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 80,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.orange.shade900, size: 28),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 241, 237, 228),

      appBar: AppBar(
        title: TextField(
          onChanged: (value) => _filterProducts(value),
          decoration: InputDecoration(
            hintText: "Cari produk AW...",
            prefixIcon: const Icon(Icons.search),
            contentPadding: const EdgeInsets.all(0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[200],
          ),
        ),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 15, top: 8),
                child: Badge(
                  isLabelVisible: cart.itemCount > 0,
                  label: Text(
                    '${cart.itemCount}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.orange,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          FutureBuilder<List<Category>>(
            future: ApiService().getCategories(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox(height: 100);
              final categories = snapshot.data!;
              return Container(
                height: 100,
                color: Colors.white,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  itemCount: categories.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildCategoryIconManual(
                        name: "Semua",
                        icon: Icons.grid_view_rounded,
                        onTap: () {
                          setState(() {
                            _searchQuery = "";
                            _filteredProducts = _allProducts;
                          });
                        },
                      );
                    }

                    final cat = categories[index - 1];
                    return _buildCategoryIcon(cat);
                  },
                ),
              );
            },
          ),

          const Divider(height: 1, color: Colors.black12),

          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasData && _allProducts.isEmpty) {
                  _allProducts = snapshot.data!;
                  _filteredProducts = _allProducts;
                }

                final displayProducts = _searchQuery.isEmpty
                    ? _allProducts
                    : _filteredProducts;

                if (displayProducts.isEmpty) {
                  return const Center(child: Text("Produk tidak ditemukan"));
                }

                return Container(
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    color: Colors.white,
                  ),

                  child: GridView.builder(
                    padding: const EdgeInsets.all(10),

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.70,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: displayProducts.length,
                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: displayProducts[index],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => ProductDetailScreen(
                              product: displayProducts[index],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
