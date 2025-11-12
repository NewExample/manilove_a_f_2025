// lib/features/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'home_repository.dart';
import 'widgets/category_item.dart';
import 'widgets/product_card.dart';
import '../search/search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final repo = HomeRepository();
  late Future<List<Category>> _categories;
  late Future<List<Product>> _products;
  bool _loggedIn = false;
  String _userName = 'Анна';

  @override
  void initState() {
    super.initState();
    _categories = repo.fetchCategories();
    _products = repo.fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text(
          'Амелия',
          style: TextStyle(color: Color(0xFF134D60), fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          IconButton(
            onPressed: () {},
            icon: SvgPicture.asset(
              'assets/icons/notice.svg',
              width: 24,
              height: 24,
              colorFilter: const ColorFilter.mode(Color(0xFF134D60), BlendMode.srcIn),
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([_categories, _products]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final categories = snapshot.data![0] as List<Category>;
          final products = snapshot.data![1] as List<Product>;
          final newProducts = products.where((p) => p.isNew).toList();
          final popularProducts = products.where((p) => p.isPopular).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _loggedIn ? 'С возвращением, $_userName!' : 'С возвращением!',
                    style: const TextStyle(
                      color: Color(0xFF134D60),
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text(
                    'Выбирайте цветы с душой и по любви',
                    style: TextStyle(color: Color(0xFF568196), fontSize: 16),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SearchScreen(allProducts: products)),
                    ),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          SvgPicture.asset('assets/icons/search.svg',
                              width: 18,
                              height: 18,
                              colorFilter: const ColorFilter.mode(
                                  Color(0xFF568196), BlendMode.srcIn)),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Название товара',
                              style: TextStyle(color: Color(0xFF9BB6C6)),
                            ),
                          ),
                          const Icon(Icons.close, color: Color(0xFF568196), size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 82,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: CategoryItem(category: categories[i]),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Новинки',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF134D60))),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 205,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: newProducts.length,
                    itemBuilder: (context, i) =>
                        ProductCard(product: newProducts[i]),
                  ),
                ),
                const SizedBox(height: 24),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Наши покупатели выбирают',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF134D60))),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 205,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: popularProducts.length,
                    itemBuilder: (context, i) =>
                        ProductCard(product: popularProducts[i]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}