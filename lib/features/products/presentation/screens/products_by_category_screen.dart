import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/providers/data_providers.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/models/product.dart';

enum SortOption { newest, priceLowHigh, priceHighLow }

class ProductsByCategoryScreen extends ConsumerStatefulWidget {
  final String categoryId;

  const ProductsByCategoryScreen({
    super.key,
    required this.categoryId,
  });

  @override
  ConsumerState<ProductsByCategoryScreen> createState() =>
      _ProductsByCategoryScreenState();
}

class _ProductsByCategoryScreenState
    extends ConsumerState<ProductsByCategoryScreen> {
  SortOption _sortOption = SortOption.newest;
  double _minPrice = 0;
  double _maxPrice = 1000;
  String? _selectedSize;
  String? _selectedColor;

  @override
  Widget build(BuildContext context) {
    final category = ref.watch(categoriesProvider).when(
          data: (categories) =>
              categories.firstWhere((c) => c.id == widget.categoryId),
          loading: () => null,
          error: (_, __) => null,
        );

    final products = ref.watch(productsByCategoryProvider(widget.categoryId));
    var filteredProducts = List<Product>.from(products);

    // Apply filters
    if (_selectedSize != null) {
      filteredProducts = filteredProducts
          .where((p) => p.sizes.contains(_selectedSize))
          .toList();
    }
    if (_selectedColor != null) {
      filteredProducts = filteredProducts
          .where((p) => p.colors.contains(_selectedColor))
          .toList();
    }
    filteredProducts = filteredProducts
        .where((p) => p.price >= _minPrice && p.price <= _maxPrice)
        .toList();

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

    final categoryName = category?.name ?? 'Category';

    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilters(context, products),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  'sort'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButton<SortOption>(
                    value: _sortOption,
                    isExpanded: true,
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
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty
                ? Center(
                    child: Text(
                      'no_products_found'.tr(),
                      style: const TextStyle(
                        color: AppTheme.textGray,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      final isTablet = constraints.maxWidth >= 600 &&
                          constraints.maxWidth < 1024;
                      final crossAxisCount = isMobile ? 2 : (isTablet ? 3 : 4);
                      final aspectRatio =
                          isMobile ? 0.65 : (isTablet ? 0.7 : 0.75);

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: aspectRatio,
                        ),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          return ProductCard(product: filteredProducts[index]);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showFilters(BuildContext context, List<Product> products) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkGray,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final allSizes = products.expand((p) => p.sizes).toSet().toList()
            ..sort();
          final allColors = products.expand((p) => p.colors).toSet().toList()
            ..sort();

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'filters'.tr(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryWhite,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'price'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                RangeSlider(
                  values: RangeValues(_minPrice, _maxPrice),
                  min: 0,
                  max: 1000,
                  divisions: 20,
                  labels: RangeLabels(
                    '\$${_minPrice.toStringAsFixed(0)}',
                    '\$${_maxPrice.toStringAsFixed(0)}',
                  ),
                  onChanged: (values) {
                    setModalState(() {
                      _minPrice = values.start;
                      _maxPrice = values.end;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'size'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('all'.tr()),
                      selected: _selectedSize == null,
                      onSelected: (selected) {
                        setModalState(() {
                          _selectedSize = null;
                        });
                      },
                    ),
                    ...allSizes.map((size) => ChoiceChip(
                          label: Text(size),
                          selected: _selectedSize == size,
                          onSelected: (selected) {
                            setModalState(() {
                              _selectedSize = selected ? size : null;
                            });
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'color'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('all'.tr()),
                      selected: _selectedColor == null,
                      onSelected: (selected) {
                        setModalState(() {
                          _selectedColor = null;
                        });
                      },
                    ),
                    ...allColors.map((color) => ChoiceChip(
                          label: Text(color),
                          selected: _selectedColor == color,
                          onSelected: (selected) {
                            setModalState(() {
                              _selectedColor = selected ? color : null;
                            });
                          },
                        )),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setModalState(() {
                            _minPrice = 0;
                            _maxPrice = 1000;
                            _selectedSize = null;
                            _selectedColor = null;
                          });
                        },
                        child: Text('reset'.tr()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {});
                          Navigator.pop(context);
                        },
                        child: Text('apply'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
