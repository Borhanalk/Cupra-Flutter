import 'product.dart';

class OrderItem {
  final String productId;
  final String productName;
  final String productNameAr;
  final String productNameHe;
  final String imageUrl;
  final double price;
  final String size;
  final String color;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productNameAr,
    required this.productNameHe,
    required this.imageUrl,
    required this.price,
    required this.size,
    required this.color,
    required this.quantity,
  });

  double get totalPrice => price * quantity;

  factory OrderItem.fromCartItem(Product product, String size, String color,
      int quantity) {
    return OrderItem(
      productId: product.id,
      productName: product.name,
      productNameAr: product.nameAr,
      productNameHe: product.nameHe,
      imageUrl: product.images.first,
      price: product.price,
      size: size,
      color: color,
      quantity: quantity,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      productNameAr: json['productNameAr'] as String,
      productNameHe: json['productNameHe'] as String,
      imageUrl: json['imageUrl'] as String,
      price: (json['price'] as num).toDouble(),
      size: json['size'] as String,
      color: json['color'] as String,
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'productNameAr': productNameAr,
      'productNameHe': productNameHe,
      'imageUrl': imageUrl,
      'price': price,
      'size': size,
      'color': color,
      'quantity': quantity,
    };
  }
}
