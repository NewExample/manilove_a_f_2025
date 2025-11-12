// lib/features/home/home_repository.dart
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Category {
  final int id;
  final String title;
  final String image;
  Category({required this.id, required this.title, required this.image});
  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(id: json['id'], title: json['title'] ?? '', image: json['image'] ?? '');
}

class Product {
  final int id;
  final String title;
  final String category;
  final String description;
  final double price;
  final Map<String, dynamic> size;
  final List<String> images;
  final bool isNew;
  final bool isPopular;     // источник «Популярные товары» и «Популярные запросы»
  final bool isFavorite;    // локальный UI-флаг для сердечка

  Product({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.size,
    required this.images,
    required this.isNew,
    required this.isPopular,
    this.isFavorite = false,
  });

  Product copyWith({bool? isFavorite}) => Product(
    id: id,
    title: title,
    category: category,
    description: description,
    price: price,
    size: size,
    images: images,
    isNew: isNew,
    isPopular: isPopular,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        title: json['title'] ?? '',
        category: json['category'] ?? '',
        description: json['description'] ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        size: json['size'] ?? <String, dynamic>{},
        images: List<String>.from(json['images'] ?? const []),
        isNew: json['isNew'] ?? false,
        isPopular: json['isPopular'] ?? false,
        isFavorite: false,
      );
}

class HomeRepository {
  Future<List<Category>> fetchCategories() async {
    final data = await rootBundle.loadString('assets/mock/products.json');
    final jsonData = json.decode(data);
    final list = (jsonData['categories'] as List)
        .map((c) => Category.fromJson(c))
        .toList();
    return list;
  }

  Future<List<Product>> fetchProducts() async {
    final data = await rootBundle.loadString('assets/mock/products.json');
    final jsonData = json.decode(data);
    final list =
        (jsonData['products'] as List).map((p) => Product.fromJson(p)).toList();
    return list;
  }
}