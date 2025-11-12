// lib/features/home/widgets/category_item.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../home/home_repository.dart';

class CategoryItem extends StatelessWidget {
  final Category category;
  const CategoryItem({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final path = category.image.trim();
    final isSvg = path.toLowerCase().endsWith('.svg');

    return SizedBox(
      width: 74,
      height: 82,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 74,
              height: 74,
              child: isSvg
                  ? SvgPicture.asset(
                      path,
                      width: 74,
                      height: 74,
                      fit: BoxFit.cover,
                      placeholderBuilder: (_) => _stub(),
                    )
                  : Image.asset(
                      path,
                      width: 74,
                      height: 74,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _stub(),
                    ),
            ),
          ),
          const SizedBox(height: 2),
          Flexible(
            child: Text(
              category.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF134D60)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stub() => Container(
        color: const Color(0xFFE5E7EB),
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      );
}