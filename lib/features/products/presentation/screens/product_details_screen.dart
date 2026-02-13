import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/providers/data_providers.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/widgets/app_layout.dart';
import '../../../../core/widgets/toast_message.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
  });

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;
  int _currentImageIndex = 0;
  bool _isWishlisted = false;

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(productByIdProvider(widget.productId));

    if (product == null) {
      return const AppLayout(
        showNavbar: false,
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
          ),
        ),
      );
    }

    if (_selectedSize == null && product.sizes.isNotEmpty) {
      _selectedSize = product.sizes.first;
    }
    if (_selectedColor == null && product.colors.isNotEmpty) {
      _selectedColor = product.colors.first;
    }

    return Scaffold(
      backgroundColor: AppTheme.primaryBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlack,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.primaryGold),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: AppTheme.primaryGold),
            onPressed: () => context.push('/cart'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: AppTheme.primaryGold),
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            icon: Icon(
              _isWishlisted ? Icons.thumb_up : Icons.thumb_up_outlined,
              color: _isWishlisted ? Colors.red : AppTheme.primaryGold,
            ),
            onPressed: () {
              setState(() {
                _isWishlisted = !_isWishlisted;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isWishlisted ? 'Add to wishlist' : 'Remove from wishlist',
                  ),
                  backgroundColor: AppTheme.primaryBlack,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                Container(
                  height: 400,
                  width: double.infinity,
                  color: AppTheme.cardDark,
                  child: CarouselSlider.builder(
                    itemCount: product.images.length,
                    itemBuilder: (context, index, realIndex) {
                      return CachedNetworkImage(
                        imageUrl: product.images[index],
                        fit: BoxFit.contain,
                        placeholder: (context, url) => Container(
                          color: AppTheme.cardDark,
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.primaryGold),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.cardDark,
                          child: const Icon(
                            Icons.error,
                            color: AppTheme.textLightGray,
                            size: 48,
                          ),
                        ),
                      );
                    },
                    options: CarouselOptions(
                      viewportFraction: 1.0,
                      onPageChanged: (index, reason) {
                        setState(() {
                          _currentImageIndex = index;
                        });
                      },
                    ),
                  ),
                ),

                if (product.images.length > 1)
                  Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: product.images.length,
                      itemBuilder: (context, index) {
                        final isSelected = _currentImageIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _currentImageIndex = index;
                            });
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryGold
                                    : AppTheme.mediumGray,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: CachedNetworkImage(
                                imageUrl: product.images[index],
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: AppTheme.cardDark,
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: AppTheme.cardDark,
                                  child: const Icon(
                                    Icons.error,
                                    color: AppTheme.textLightGray,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryWhite,
                                fontFamily: AppTheme.fontFamily,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '₪${product.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGold,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppTheme.primaryGold,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${product.rating}',
                        style: const TextStyle(
                          color: AppTheme.primaryWhite,
                          fontSize: 16,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${product.reviewCount} ${'reviews'.tr()})',
                        style: const TextStyle(
                          color: AppTheme.textLightGray,
                          fontSize: 14,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'description'.tr(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryWhite,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.description,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.textLightGray,
                      fontFamily: AppTheme.fontFamily,
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    'size'.tr(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryWhite,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: product.sizes.map((size) {
                      final isSelected = _selectedSize == size;
                      return ChoiceChip(
                        label: Text(size),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedSize = size;
                          });
                        },
                        selectedColor: AppTheme.primaryGold,
                        backgroundColor: AppTheme.cardDark,
                        labelStyle: TextStyle(
                          color: isSelected ? AppTheme.primaryBlack : AppTheme.primaryWhite,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontFamily: AppTheme.fontFamily,
                        ),
                        side: BorderSide(
                          color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    'color'.tr(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryWhite,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: product.colors.map((color) {
                      final isSelected = _selectedColor == color;
                      return ChoiceChip(
                        label: Text(color),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedColor = color;
                          });
                        },
                        selectedColor: AppTheme.primaryGold,
                        backgroundColor: AppTheme.cardDark,
                        labelStyle: TextStyle(
                          color: isSelected ? AppTheme.primaryBlack : AppTheme.primaryWhite,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontFamily: AppTheme.fontFamily,
                        ),
                        side: BorderSide(
                          color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'quantity'.tr(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryWhite,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.mediumGray),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, color: AppTheme.primaryWhite),
                              onPressed: () {
                                if (_quantity > 1) {
                                  setState(() {
                                    if (_quantity > 1) {
                                      setState(() {
                                        _quantity--;
                                      });
                                    }
                                  });
                                }
                              },
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryWhite,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, color: AppTheme.primaryWhite),
                              onPressed: () {
                                setState(() {
                                  const availableStock = 100;
                                  if (_quantity < availableStock) {
                                    setState(() {
                                      _quantity++;
                                    });
                                  } else {
                                    ToastMessage.showError(context, 'insufficient_stock'.tr());
                                  }
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryGold.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (_selectedSize == null || _selectedColor == null) {
                      ToastMessage.showError(context, 'Please select size and color');
                      return;
                    }

                    if (_quantity <= 0) {
                      ToastMessage.showError(context, 'quantity_invalid'.tr());
                      return;
                    }

                    const availableStock = 100;
                    if (_quantity > availableStock) {
                      ToastMessage.showError(context, 'insufficient_stock'.tr());
                      return;
                    }

                    final validationError = ref.read(cartProvider.notifier)
                        .validateAddItem(product, _selectedSize!, _selectedColor!, quantity: _quantity);
                    
                    if (validationError != null) {
                      ToastMessage.showError(context, validationError);
                      return;
                    }

                    ref.read(cartProvider.notifier).addItem(
                          product,
                          _selectedSize!,
                          _selectedColor!,
                          quantity: _quantity,
                        );
                    
                    ToastMessage.showSuccess(
                      context,
                      '${'add_to_cart'.tr()}: ${product.name}',
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.primaryGold, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'add_to_cart'.tr(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryGold,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    if (_selectedSize != null && _selectedColor != null) {
                      for (int i = 0; i < _quantity; i++) {
                        ref.read(cartProvider.notifier).addItem(
                              product,
                              _selectedSize!,
                              _selectedColor!,
                            );
                      }
                      context.push('/checkout');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGold,
                    foregroundColor: AppTheme.primaryBlack,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    shadowColor: AppTheme.primaryGold.withOpacity(0.3),
                  ).copyWith(
                    overlayColor: WidgetStateProperty.resolveWith<Color?>(
                      (Set<WidgetState> states) {
                        if (states.contains(WidgetState.hovered)) {
                          return AppTheme.primaryGold.withOpacity(0.8);
                        }
                        if (states.contains(WidgetState.pressed)) {
                          return AppTheme.primaryGold.withOpacity(0.7);
                        }
                        return null;
                      },
                    ),
                  ),
                  child: Text(
                    'buy_now'.tr(),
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
    );
  }
}
