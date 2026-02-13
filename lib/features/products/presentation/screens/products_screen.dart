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
import '../../../../core/models/product.dart';

enum SortOption { newest, priceLowHigh, priceHighLow }

class ProductsScreen extends ConsumerStatefulWidget {
  final String? category;

  const ProductsScreen({
    super.key,
    this.category,
  });

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  SortOption _sortOption = SortOption.newest;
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
          var filteredProducts = List<Product>.from(products);

          // Apply category filter
          if (widget.category != null) {
            // Map category IDs to actual category IDs from data
            // This is a simplified mapping - adjust based on your data
            filteredProducts = filteredProducts.where((p) {
              // You'll need to adjust this based on your actual category structure
              return true; // Placeholder
            }).toList();
          }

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
          if (_activeFilters.containsKey('categories') &&
              (_activeFilters['categories'] as List).isNotEmpty) {
            filteredProducts = filteredProducts
                .where((p) => (_activeFilters['categories'] as List)
                    .contains(p.categoryId))
                .toList();
          }
          if (_activeFilters.containsKey('minRating')) {
            filteredProducts = filteredProducts
                .where((p) => p.rating >= _activeFilters['minRating'])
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
                // Breadcrumb and Filter Button
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  color: AppTheme.primaryBlack,
                  child: Row(
                    children: [
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => context.go('/home'),
                            child: Text(
                              'home_page'.tr(),
                              style: const TextStyle(
                                color: AppTheme.textLightGray,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ),
                          const Text(
                            ' / ',
                            style: TextStyle(color: AppTheme.textLightGray),
                          ),
                          Text(
                            'products_page'.tr(),
                            style: const TextStyle(
                              color: AppTheme.primaryGold,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          _activeFilters.isNotEmpty
                              ? Icons.filter_alt
                              : Icons.filter_alt_outlined,
                          color: _activeFilters.isNotEmpty
                              ? AppTheme.primaryGold
                              : AppTheme.textLightGray,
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
                      // Global empty state when Supabase products table is empty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                size: 72,
                                color: AppTheme.textLightGray,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'products_empty_state_message'.tr(),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.textLightGray,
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
                          // No results after filters/search
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: AppTheme.textLightGray,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'no_products_found'.tr(),
                                    style: const TextStyle(
                                      color: AppTheme.textLightGray,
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
            final isTablet =
                constraints.maxWidth >= 600 && constraints.maxWidth < 1024;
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
                color: AppTheme.textLightGray,
              ),
              const SizedBox(height: 16),
              Text(
                'products_error_state_message'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textLightGray,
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
