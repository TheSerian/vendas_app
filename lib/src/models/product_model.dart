import 'package:uuid/uuid.dart';

class ProductModel {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final bool isFavorite;

  ProductModel({
    String? id,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.category = 'Geral',
    this.isFavorite = false,
  }) : id = id ?? const Uuid().v4();

  ProductModel copyWith({
    String? id,
    String? name,
    double? price,
    String? imageUrl,
    String? category,
    bool? isFavorite,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'price': price,
        'image_url': imageUrl,
        'category': category,
        'is_favorite': isFavorite ? 1 : 0,
      };

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['image_url'] as String,
      category: map['category'] as String? ?? 'Geral',
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }
}
