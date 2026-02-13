import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/widgets/app_layout.dart';
import '../../../../core/widgets/toast_message.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final shipping = 50.0;
    final discount = 0.0;
    final total = subtotal + shipping - discount;

    return AppLayout(
      title: 'cart_page'.tr(),
      child: cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: AppTheme.textGray,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'empty_cart'.tr(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textGray,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => context.go('/home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      foregroundColor: AppTheme.primaryBlack,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    child: Text(
                      'continue_shopping'.tr(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        color: AppTheme.darkGray,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: item.product.images.first,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: 100,
                                    height: 100,
                                    color: AppTheme.primaryBlack,
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            AppTheme.primaryGold),
                                      ),
                                    ),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    width: 100,
                                    height: 100,
                                    color: AppTheme.primaryBlack,
                                    child: const Icon(
                                      Icons.error,
                                      color: AppTheme.textGray,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryWhite,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${'size'.tr()}: ${item.selectedSize}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppTheme.textGray,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${'color'.tr()}: ${item.selectedColor}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppTheme.textGray,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '₪${item.product.price.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryGold,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryBlack,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppTheme.mediumGray),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove,
                                            color: AppTheme.primaryWhite,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            if (item.quantity > 1) {
                                              ref
                                                  .read(cartProvider.notifier)
                                                  .updateQuantity(item, item.quantity - 1);
                                            } else {
                                              ref.read(cartProvider.notifier).removeItem(item);
                                              ToastMessage.showInfo(context, 'Item removed from cart');
                                            }
                                          },
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16),
                                          child: Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                              color: AppTheme.primaryWhite,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: AppTheme.fontFamily,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.add,
                                            color: AppTheme.primaryWhite,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            final validationError = ref
                                                .read(cartProvider.notifier)
                                                .validateUpdateQuantity(item, item.quantity + 1);
                                            
                                            if (validationError != null) {
                                              ToastMessage.showError(context, validationError);
                                            } else {
                                              ref
                                                  .read(cartProvider.notifier)
                                                  .updateQuantity(item, item.quantity + 1);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () {
                                      ref.read(cartProvider.notifier).removeItem(item);
                                      ToastMessage.showInfo(context, 'Item removed from cart');
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.darkGray,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlack.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlack,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.primaryGold.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'subtotal'.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: AppTheme.textLightGray,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                  Text(
                                    '₪${subtotal.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: AppTheme.primaryWhite,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'shipping'.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: AppTheme.textLightGray,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                  Text(
                                    '₪${shipping.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: AppTheme.primaryWhite,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (discount > 0)
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'discount'.tr(),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: AppTheme.textLightGray,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                    Text(
                                      '-₪${discount.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.green,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                  ],
                                ),
                              if (discount > 0) const SizedBox(height: 12),
                              const Divider(color: AppTheme.mediumGray),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'to_pay'.tr(),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryWhite,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                  Text(
                                    '₪${total.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryGold,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => context.push('/checkout'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryGold,
                              foregroundColor: AppTheme.primaryBlack,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 4,
                              shadowColor: AppTheme.primaryGold.withOpacity(0.3),
                            ),
                            child: Text(
                              'proceed_to_checkout'.tr(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
