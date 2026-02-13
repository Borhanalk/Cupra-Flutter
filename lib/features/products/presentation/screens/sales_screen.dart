import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/providers/data_providers.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/app_layout.dart';
import '../../../../core/widgets/filters_drawer.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../../core/widgets/gold_button.dart';

enum SortOption { newest, priceLowHigh, priceHighLow, discountHighLow }

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  SortOption _sortOption = SortOption.discountHighLow;
  Map<String, dynamic> _activeFilters = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return AppLayout(
      showSearch: true,
      searchController: _searchController,
      child: productsAsync.when(
        data: (products) {
          final hasAnyProducts = products.isNotEmpty;
          // Filter only products with discount (price < original price or has discount flag)
          // For now, we'll use products with isNewArrival as a placeholder for sales
          // In production, you should add isSale or discount field to Product model
          var filteredProducts = products.where((p) {
            // Filter products that are on sale
            // This is a placeholder - in production, check actual discount field
            return p.isNewArrival || p.price < 500; // Example: products under 500₪ are on sale
          }).toList();

          // Apply search filter
          if (_searchController.text.isNotEmpty) {
            filteredProducts = filteredProducts.where((p) {
              final searchLower = _searchController.text.toLowerCase();
              return p.name.toLowerCase().contains(searchLower) ||
                  p.description.toLowerCase().contains(searchLower);
            }).toList();
          }

          // Apply filters from drawer
          if (_activeFilters.containsKey('sizes') &&
              (_activeFilters['sizes'] as List).isNotEmpty) {
            filteredProducts = filteredProducts
                .where((p) => p.sizes.any(
                    (size) => (_activeFilters['sizes'] as List).contains(size)))
                .toList();
          }
          if (_activeFilters.containsKey('colors') &&
              (_activeFilters['colors'] as List).isNotEmpty) {
            filteredProducts = filteredProducts
                .where((p) => p.colors.any((color) =>
                    (_activeFilters['colors'] as List).contains(color)))
                .toList();
          }
          if (_activeFilters.containsKey('minPrice') &&
              _activeFilters.containsKey('maxPrice')) {
            filteredProducts = filteredProducts
                .where((p) =>
                    p.price >= _activeFilters['minPrice'] &&
                    p.price <= _activeFilters['maxPrice'])
                .toList();
          }

          // Apply sort
          switch (_sortOption) {
            case SortOption.newest:
              filteredProducts.sort((a, b) => b.id.compareTo(a.id));
              break;
            case SortOption.priceLowHigh:
              filteredProducts.sort((a, b) => a.price.compareTo(b.price));
              break;
            case SortOption.priceHighLow:
              filteredProducts.sort((a, b) => b.price.compareTo(a.price));
              break;
            case SortOption.discountHighLow:
              // Sort by discount percentage (highest first)
              // For now, sort by price (lowest first) as placeholder
              filteredProducts.sort((a, b) => a.price.compareTo(b.price));
              break;
          }

          return Scaffold(
            key: _scaffoldKey,
            endDrawer: FiltersDrawer(
              initialFilters: _activeFilters,
              onApplyFilters: (filters) {
                setState(() {
                  _activeFilters = filters;
                });
              },
              onReset: () {
                setState(() {
                  _activeFilters = {};
                });
              },
            ),
            body: Column(
              children: [
                // Header with Title and Filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  color: AppTheme.darkGray,
                  child: Row(
                    children: [
                      // Breadcrumb
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => context.go('/home'),
                            child: Text(
                              'home_page'.tr(),
                              style: const TextStyle(
                                color: AppTheme.textGray,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ),
                          const Text(
                            ' / ',
                            style: TextStyle(color: AppTheme.textGray),
                          ),
                          Text(
                            'sales'.tr(),
                            style: const TextStyle(
                              color: AppTheme.primaryWhite,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Filter Button
                      IconButton(
                        icon: Icon(
                          _activeFilters.isNotEmpty
                              ? Icons.filter_alt
                              : Icons.filter_alt_outlined,
                          color: _activeFilters.isNotEmpty
                              ? AppTheme.primaryGold
                              : AppTheme.primaryWhite,
                        ),
                        onPressed: () {
                          _scaffoldKey.currentState?.openEndDrawer();
                        },
                      ),
                      // Sort Dropdown
                      const SizedBox(width: 8),
                      DropdownButton<SortOption>(
                        value: _sortOption,
                        dropdownColor: AppTheme.darkGray,
                        style: const TextStyle(color: AppTheme.primaryWhite),
                        items: [
                          DropdownMenuItem(
                            value: SortOption.discountHighLow,
                            child: Text('discount_high_low'.tr()),
                          ),
                          DropdownMenuItem(
                            value: SortOption.newest,
                            child: Text('newest'.tr()),
                          ),
                          DropdownMenuItem(
                            value: SortOption.priceLowHigh,
                            child: Text('price_low_high'.tr()),
                          ),
                          DropdownMenuItem(
                            value: SortOption.priceHighLow,
                            child: Text('price_high_low'.tr()),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _sortOption = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),

                // Products Grid
                Expanded(
                  child: !hasAnyProducts
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                size: 72,
                                color: AppTheme.textGray,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'products_empty_state_message'.tr(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.textGray,
                                  fontSize: 18,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                              const SizedBox(height: 24),
                              GoldButton(
                                text: 'refresh'.tr(),
                                icon: Icons.refresh,
                                onPressed: () => ref.invalidate(productsProvider),
                                width: 200,
                              ),
                            ],
                          ),
                        )
                      : (filteredProducts.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.local_offer_outlined,
                                    size: 64,
                                    color: AppTheme.textGray,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'no_products_found'.tr(),
                                    style: const TextStyle(
                                      color: AppTheme.textGray,
                                      fontSize: 18,
                                      fontFamily: AppTheme.fontFamily,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final isMobile = constraints.maxWidth < 600;
                                final isTablet = constraints.maxWidth >= 600 &&
                                    constraints.maxWidth < 1024;
                                final crossAxisCount =
                                    isMobile ? 2 : (isTablet ? 3 : 4);
                                final aspectRatio =
                                    isMobile ? 0.65 : (isTablet ? 0.7 : 0.75);

                                return GridView.builder(
                                  padding: const EdgeInsets.all(16),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: aspectRatio,
                                  ),
                                  itemCount: filteredProducts.length,
                                  itemBuilder: (context, index) {
                                    return ProductCard(
                                      product: filteredProducts[index],
                                    );
                                  },
                                );
                              },
                            )),
                ),
              ],
            ),
          );
        },
        loading: () => LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;
            final isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 1024;
            final crossAxisCount = isMobile ? 2 : (isTablet ? 3 : 4);
            final aspectRatio = isMobile ? 0.65 : (isTablet ? 0.7 : 0.75);
            
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: aspectRatio,
              ),
              itemCount: 8,
              itemBuilder: (context, index) {
                return const ProductCardSkeleton();
              },
            );
          },
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppTheme.textGray,
              ),
              const SizedBox(height: 16),
              Text(
                'products_error_state_message'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textGray,
                  fontSize: 18,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              const SizedBox(height: 24),
              GoldButton(
                text: 'retry'.tr(),
                icon: Icons.refresh,
                onPressed: () => ref.invalidate(productsProvider),
                width: 200,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
