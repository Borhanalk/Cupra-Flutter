class Category {
  final String id;
  final String name;
  final String nameAr;
  final String nameHe;
  final String imageUrl;

  Category({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.nameHe,
    required this.imageUrl,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      nameAr: json['nameAr'] as String,
      nameHe: json['nameHe'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameAr': nameAr,
      'nameHe': nameHe,
      'imageUrl': imageUrl,
    };
  }
}
