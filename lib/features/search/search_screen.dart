import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/app_nav.dart';
import '../home/home_repository.dart';

class SearchScreen extends StatefulWidget {
  final List<Product> allProducts;
  const SearchScreen({super.key, required this.allProducts});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final q = _controller.text.trim();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Product> get _popular =>
      widget.allProducts.where((p) => p.isPopular).toList();

  List<Product> get _results {
    if (_query.isEmpty) return const [];
    final q = _query.toLowerCase();
    return widget.allProducts.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF7F3EF);
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Амелия',
          style: TextStyle(color: Color(0xFF134D60), fontSize: 18),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          children: [
            _SearchField(controller: _controller),
            const SizedBox(height: 16),
            if (_query.isEmpty)
              _PopularList(products: _popular)
            else
              _ResultList(products: _results),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Начните поиск...',
                border: InputBorder.none,
              ),
              textInputAction: TextInputAction.search,
            ),
          ),
          GestureDetector(
            onTap: () => controller.clear(),
            child: const Icon(Icons.close, color: Color(0xFF568196), size: 18),
          ),
        ],
      ),
    );
  }
}

class _PopularList extends StatelessWidget {
  final List<Product> products;
  const _PopularList({required this.products});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Популярные запросы',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF134D60),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          ...products.map((p) => _SearchRow(product: p)),
        ],
      ),
    );
  }
}

class _ResultList extends StatelessWidget {
  final List<Product> products;
  const _ResultList({required this.products});

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text('Ничего не найдено',
              style: TextStyle(color: Color(0xFF568196))),
        ),
      );
    }
    return Expanded(
      child: ListView.builder(
        itemCount: products.length,
        itemBuilder: (_, i) => _SearchRow(product: products[i]),
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  final Product product;
  const _SearchRow({required this.product});

  @override
  Widget build(BuildContext context) {
    final img = product.images.isNotEmpty ? product.images.first : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 44,
            height: 44,
            child: img.isNotEmpty
                ? Image.asset(
                    img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _stub(),
                  )
                : _stub(),
          ),
        ),
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              color: Color(0xFF134D60), fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          product.category.isNotEmpty ? product.category : product.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF9BB6C6)),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFF568196)),
        onTap: () {
          AppNav.searchNav.currentState!
              .pushNamed('/product', arguments: product);
        },
      ),
    );
  }

  Widget _stub() => Container(
        color: const Color(0xFFE5E7EB),
        child: const Icon(Icons.image, color: Colors.grey),
      );
}