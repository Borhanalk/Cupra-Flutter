import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../utils/validators.dart';

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    return [];
  }

  // Validate stock before adding
  String? validateAddItem(Product product, String size, String color, {int quantity = 1}) {
    // Mock stock check - in real app, check actual stock
    const availableStock = 100; // This should come from product stock
    
    final validationError = Validators.quantityAgainstStock(quantity, availableStock);
    return validationError;
  }

  void addItem(Product product, String size, String color, {int quantity = 1}) {
    // Validate quantity
    if (quantity <= 0) {
      return; // Invalid quantity
    }

    // Mock stock check - in real app, check actual stock
    const availableStock = 100;
    if (quantity > availableStock) {
      return; // Insufficient stock
    }

    final existingItemIndex = state.indexWhere(
      (item) =>
          item.product.id == product.id &&
          item.selectedSize == size &&
          item.selectedColor == color,
    );

    if (existingItemIndex >= 0) {
      final existingItem = state[existingItemIndex];
      final newQuantity = existingItem.quantity + quantity;
      
      // Validate total quantity doesn't exceed stock
      if (newQuantity > availableStock) {
        return; // Insufficient stock
      }

      final updatedItems = List<CartItem>.from(state);
      updatedItems[existingItemIndex] = updatedItems[existingItemIndex]
          .copyWith(quantity: newQuantity);
      state = updatedItems;
    } else {
      state = [...state, CartItem(product: product, selectedSize: size, selectedColor: color, quantity: quantity)];
    }
  }

  void removeItem(CartItem item) {
    state = state.where((cartItem) => cartItem != item).toList();
  }

  // Validate quantity update against stock
  String? validateUpdateQuantity(CartItem item, int quantity) {
    if (quantity <= 0) {
      return 'quantity_invalid'.tr();
    }

    // Mock stock check - in real app, check actual stock
    const availableStock = 100;
    return Validators.quantityAgainstStock(quantity, availableStock);
  }

  void updateQuantity(CartItem item, int quantity) {
    if (quantity <= 0) {
      removeItem(item);
      return;
    }

    // Mock stock check - in real app, check actual stock
    const availableStock = 100;
    if (quantity > availableStock) {
      return; // Insufficient stock - don't update
    }

    final index = state.indexOf(item);
    if (index >= 0) {
      final updatedItems = List<CartItem>.from(state);
      updatedItems[index] = updatedItems[index].copyWith(quantity: quantity);
      state = updatedItems;
    }
  }

  // Validate cart before checkout
  String? validateCartForCheckout() {
    if (state.isEmpty) {
      return 'empty_cart_checkout'.tr();
    }

    // Check if any item is out of stock
    for (final item in state) {
      const availableStock = 100; // Mock - should check actual stock
      if (item.quantity > availableStock) {
        return 'cart_item_out_of_stock'.tr();
      }
    }

    return null; // Cart is valid
  }

  void clearCart() {
    state = [];
  }

  double get totalPrice {
    return state.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  int get itemCount {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(() {
  return CartNotifier();
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0.0, (sum, item) => sum + item.totalPrice);
});

final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});
