import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class SupabaseDataService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Map<String, dynamic> _snakeToCamel(Map<String, dynamic> map) {
    final result = <String, dynamic>{};
    for (final e in map.entries) {
      final key = e.key.replaceAllMapped(
        RegExp(r'_([a-z])'),
        (m) => (m.group(1) ?? '').toUpperCase(),
      );
      result[key] = e.value;
    }
    return result;
  }

  static Future<List<Category>> getCategories() async {
    try {
      final res = await _client.from('categories').select().order('created_at');
      final list = res as List<dynamic>? ?? [];
      return list
          .map((e) => Category.fromJson(_snakeToCamel(Map<String, dynamic>.from(e as Map))))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<List<Product>> getProducts() async {
    try {
      final res = await _client.from('products').select().order('created_at');
      final list = res as List<dynamic>? ?? [];
      return list.map((e) {
        final m = _snakeToCamel(Map<String, dynamic>.from(e as Map));
        if (m['images'] is List) {
          m['images'] = (m['images'] as List).map((x) => x.toString()).toList();
        } else {
          m['images'] = <String>[];
        }
        if (m['sizes'] is List) {
          m['sizes'] = (m['sizes'] as List).map((x) => x.toString()).toList();
        } else {
          m['sizes'] = <String>[];
        }
        if (m['colors'] is List) {
          m['colors'] = (m['colors'] as List).map((x) => x.toString()).toList();
        } else {
          m['colors'] = <String>[];
        }
        m['id'] = m['id']?.toString();
        m['categoryId'] = m['categoryId']?.toString();
        return Product.fromJson(m);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<String?> createOrder({
    required List<OrderItem> items,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
    String? userId,
  }) async {
    try {
      final orderRes = await _client.from('orders').insert({
        'user_id': userId,
        'total_amount': totalAmount,
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod,
        'status': 'pending',
      }).select('id').single();

      final orderId = orderRes['id'] as String?;
      if (orderId == null) return null;

      for (final item in items) {
        await _client.from('order_items').insert({
          'order_id': orderId,
          'product_id': item.productId,
          'product_name': item.productName,
          'product_name_ar': item.productNameAr,
          'product_name_he': item.productNameHe,
          'image_url': item.imageUrl,
          'price': item.price,
          'size': item.size,
          'color': item.color,
          'quantity': item.quantity,
        });
      }
      return orderId;
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<Order>> getOrders({String? userId}) async {
    try {
      var query = _client.from('orders').select();
      if (userId != null && userId.isNotEmpty) {
        query = query.eq('user_id', userId);
      }
      final res = await query.order('created_at', ascending: false);
      final list = res as List<dynamic>? ?? [];
      final orders = <Order>[];
      for (final o in list) {
        final orderMap = Map<String, dynamic>.from(o as Map);
        final orderId = orderMap['id']?.toString();
        if (orderId == null) continue;
        final itemsRes = await _client.from('order_items').select().eq('order_id', orderId);
        final itemsList = itemsRes as List<dynamic>? ?? [];
        final items = itemsList.map((i) {
          final m = Map<String, dynamic>.from(i as Map);
          return OrderItem(
            productId: m['product_id']?.toString() ?? '',
            productName: m['product_name'] as String? ?? '',
            productNameAr: m['product_name_ar'] as String? ?? '',
            productNameHe: m['product_name_he'] as String? ?? '',
            imageUrl: m['image_url'] as String? ?? '',
            price: (m['price'] as num?)?.toDouble() ?? 0,
            size: m['size'] as String? ?? '',
            color: m['color'] as String? ?? '',
            quantity: m['quantity'] as int? ?? 0,
          );
        }).toList();
        orders.add(Order(
          id: orderId,
          date: DateTime.tryParse(orderMap['created_at']?.toString() ?? '') ?? DateTime.now(),
          items: items,
          totalAmount: (orderMap['total_amount'] as num?)?.toDouble() ?? 0,
          shippingAddress: orderMap['shipping_address'] as String? ?? '',
          paymentMethod: orderMap['payment_method'] as String? ?? '',
          status: _orderStatusFromString(orderMap['status'] as String?),
        ));
      }
      return orders;
    } catch (e) {
      return [];
    }
  }

  static OrderStatus _orderStatusFromString(String? s) {
    switch (s?.toLowerCase()) {
      case 'processing':
        return OrderStatus.processing;
      case 'shipped':
        return OrderStatus.shipped;
      case 'delivered':
        return OrderStatus.delivered;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  static Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _client.from('orders').update({
      'status': status.name,
    }).eq('id', orderId);
  }

  static Future<String?> insertCategory(Category category) async {
    final res = await _client.from('categories').insert({
      'name': category.name,
      'name_ar': category.nameAr,
      'name_he': category.nameHe,
      'image_url': category.imageUrl,
    }).select('id').single();
    return res['id']?.toString();
  }

  static Future<void> updateCategory(Category category) async {
    await _client.from('categories').update({
      'name': category.name,
      'name_ar': category.nameAr,
      'name_he': category.nameHe,
      'image_url': category.imageUrl,
    }).eq('id', category.id);
  }

  static Future<void> deleteCategory(String id) async {
    await _client.from('categories').delete().eq('id', id);
  }

  static Future<String?> insertProduct(Product product) async {
    final res = await _client.from('products').insert({
      'category_id': product.categoryId,
      'name': product.name,
      'name_ar': product.nameAr,
      'name_he': product.nameHe,
      'description': product.description,
      'description_ar': product.descriptionAr,
      'description_he': product.descriptionHe,
      'price': product.price,
      'images': product.images,
      'sizes': product.sizes,
      'colors': product.colors,
      'rating': product.rating,
      'review_count': product.reviewCount,
      'is_featured': product.isFeatured,
      'is_new_arrival': product.isNewArrival,
    }).select('id').single();
    return res['id']?.toString();
  }

  static Future<void> updateProduct(Product product) async {
    await _client.from('products').update({
      'category_id': product.categoryId,
      'name': product.name,
      'name_ar': product.nameAr,
      'name_he': product.nameHe,
      'description': product.description,
      'description_ar': product.descriptionAr,
      'description_he': product.descriptionHe,
      'price': product.price,
      'images': product.images,
      'sizes': product.sizes,
      'colors': product.colors,
      'rating': product.rating,
      'review_count': product.reviewCount,
      'is_featured': product.isFeatured,
      'is_new_arrival': product.isNewArrival,
    }).eq('id', product.id);
  }

  static Future<void> deleteProduct(String id) async {
    await _client.from('products').delete().eq('id', id);
  }
}

