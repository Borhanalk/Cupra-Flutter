class Product {
  final String id;
  final String name;
  final String nameAr;
  final String nameHe;
  final String description;
  final String descriptionAr;
  final String descriptionHe;
  final double price;
  final List<String> images;
  final String categoryId;
  final List<String> sizes;
  final List<String> colors;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isNewArrival;

  Product({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.nameHe,
    required this.description,
    required this.descriptionAr,
    required this.descriptionHe,
    required this.price,
    required this.images,
    required this.categoryId,
    required this.sizes,
    required this.colors,
    required this.rating,
    required this.reviewCount,
    required this.isFeatured,
    required this.isNewArrival,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      nameHe: json['nameHe'] as String,
      description: json['description'] as String,
      descriptionAr: json['descriptionAr'] as String,
      descriptionHe: json['descriptionHe'] as String,
      price: (json['price'] as num).toDouble(),
      images: List<String>.from(json['images'] as List),
      categoryId: json['categoryId'] as String,
      sizes: List<String>.from(json['sizes'] as List),
      colors: List<String>.from(json['colors'] as List),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isNewArrival: json['isNewArrival'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
      'nameHe': nameHe,
      'description': description,
      'descriptionAr': descriptionAr,
      'descriptionHe': descriptionHe,
      'price': price,
      'images': images,
      'categoryId': categoryId,
      'sizes': sizes,
      'colors': colors,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFeatured': isFeatured,
      'isNewArrival': isNewArrival,
    };
  }
}
