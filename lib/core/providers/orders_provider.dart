import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/cart_item.dart';
import '../services/supabase_data_service.dart';

class OrdersNotifier extends Notifier<List<Order>> {
  @override
  List<Order> build() {
    return [];
  }

  Future<void> loadOrders(String? userId) async {
    state = await SupabaseDataService.getOrders(userId: userId);
  }

  String? validateOrder(List<CartItem> cartItems, double shipping, double discount) {
    if (cartItems.isEmpty) {
      return 'empty_cart_checkout'.tr();
    }
    for (final item in cartItems) {
      if (item.quantity <= 0) {
        return 'quantity_invalid'.tr();
      }
      const availableStock = 100;
      if (item.quantity > availableStock) {
        return 'cart_item_out_of_stock'.tr();
      }
    }
    final orderItems = cartItems
        .map((item) => OrderItem.fromCartItem(
            item.product, item.selectedSize, item.selectedColor, item.quantity))
        .toList();
    final subtotal = orderItems.fold(0.0, (sum, item) => sum + item.totalPrice);
    final totalAmount = subtotal + shipping - discount;
    if (totalAmount <= 0) {
      return 'Invalid order total';
    }
    return null;
  }

  Future<String?> addOrder(
    List<CartItem> cartItems,
    String address,
    String paymentMethod, {
    double shipping = 50.0,
    double discount = 0.0,
    String? userId,
  }) async {
    final validationError = validateOrder(cartItems, shipping, discount);
    if (validationError != null) {
      throw Exception(validationError);
    }

    final orderItems = cartItems
        .map((item) => OrderItem.fromCartItem(
            item.product, item.selectedSize, item.selectedColor, item.quantity))
        .toList();
    final subtotal = orderItems.fold(0.0, (sum, item) => sum + item.totalPrice);
    final totalAmount = subtotal + shipping - discount;

    if (totalAmount < 0) {
      throw Exception('Order total cannot be negative');
    }

    final orderId = await SupabaseDataService.createOrder(
      items: orderItems,
      totalAmount: totalAmount,
      shippingAddress: address,
      paymentMethod: paymentMethod,
      userId: userId,
    );

    if (orderId != null) {
      final order = Order(
        id: orderId,
        date: DateTime.now(),
        items: orderItems,
        totalAmount: totalAmount,
        shippingAddress: address,
        paymentMethod: paymentMethod,
        status: OrderStatus.pending,
      );
      state = [order, ...state];
    }
    return orderId;
  }

  Order? getOrderById(String orderId) {
    try {
      return state.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    await SupabaseDataService.updateOrderStatus(orderId, newStatus);
    state = state.map((order) {
      if (order.id == orderId) {
        return Order(
          id: order.id,
          date: order.date,
          items: order.items,
          totalAmount: order.totalAmount,
          shippingAddress: order.shippingAddress,
          paymentMethod: order.paymentMethod,
          status: newStatus,
        );
      }
      return order;
    }).toList();
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<Order>>(() {
  return OrdersNotifier();
});
