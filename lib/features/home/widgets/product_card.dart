// lib/features/home/widgets/product_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/app_nav.dart';
import '../../../core/cart.dart';
import '../../home/home_repository.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.product.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final img = p.images.isNotEmpty ? p.images.first : '';

    return GestureDetector(
      onTap: () => AppNav.homeNav.currentState!.pushNamed('/product', arguments: p),
      child: Container(
        width: 188,
        height: 205,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 110,
              width: double.infinity,
              child: img.isNotEmpty
                  ? Image.asset(img, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _imageStub())
                  : _imageStub(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, color: Color(0xFF134D60), fontSize: 14)),
                    Text(
                      p.category.isNotEmpty ? p.category : p.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF9BB6C6), fontSize: 12, height: 1.2),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text('${p.price.toInt()}₽',
                            style: const TextStyle(
                                color: Color(0xFF134D60),
                                fontSize: 14,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(() => isFavorite = !isFavorite),
                          child: SvgPicture.asset(
                            isFavorite ? 'assets/icons/favorite.svg' : 'assets/icons/unfavorite.svg',
                            width: 20,
                            height: 20,
                            colorFilter:
                                const ColorFilter.mode(Color(0xFFFF8920), BlendMode.srcIn),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          height: 32,
                          width: 92,
                          child: ElevatedButton(
                            onPressed: () {
                              Cart.instance.add(p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Добавлено в корзину'),
                                  duration: const Duration(milliseconds: 900),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: const Color(0xFF134D60),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF8920),
                              elevation: 0,
                              padding: EdgeInsets.zero,
                              shape:
                                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text('В корзину',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imageStub() => Container(
        color: const Color(0xFFE5E7EB),
        child: const Center(child: Icon(Icons.image_not_supported, color: Colors.grey)),
      );
}