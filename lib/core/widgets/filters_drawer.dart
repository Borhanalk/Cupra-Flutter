import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../app/theme/app_theme.dart';

class FiltersDrawer extends StatefulWidget {
  final Map<String, dynamic> initialFilters;
  final Function(Map<String, dynamic>) onApplyFilters;
  final Function() onReset;

  const FiltersDrawer({
    super.key,
    required this.initialFilters,
    required this.onApplyFilters,
    required this.onReset,
  });

  @override
  State<FiltersDrawer> createState() => _FiltersDrawerState();
}

class _FiltersDrawerState extends State<FiltersDrawer> {
  // Size options
  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  Set<String> _selectedSizes = {};

  // Availability
  String? _availability;

  // Categories
  final List<Map<String, String>> _categories = [
    {'id': 'shirts', 'name': 'shirts'.tr()},
    {'id': 't_shirts', 'name': 't_shirts'.tr()},
    {'id': 'polo', 'name': 'polo'.tr()},
    {'id': 'pants', 'name': 'pants'.tr()},
    {'id': 'jeans', 'name': 'jeans'.tr()},
    {'id': 'jackets', 'name': 'jackets'.tr()},
    {'id': 'suits', 'name': 'suits'.tr()},
    {'id': 'shoes', 'name': 'shoes'.tr()},
    {'id': 'accessories', 'name': 'accessories'.tr()},
  ];
  Set<String> _selectedCategories = {};

  // Colors with color values
  final List<Map<String, dynamic>> _colors = [
    {'name': 'black', 'nameHe': 'black'.tr(), 'color': Colors.black},
    {'name': 'white', 'nameHe': 'white'.tr(), 'color': Colors.white},
    {'name': 'gray', 'nameHe': 'gray'.tr(), 'color': Colors.grey},
    {'name': 'beige', 'nameHe': 'beige'.tr(), 'color': const Color(0xFFF5F5DC)},
    {'name': 'navy', 'nameHe': 'navy'.tr(), 'color': const Color(0xFF001F3F)},
  ];
  Set<String> _selectedColors = {};

  // Price range
  double _minPrice = 0;
  double _maxPrice = 2000;

  // Collections
  final List<Map<String, String>> _collections = [
    {'id': 'new', 'name': 'new_arrivals'.tr()},
    {'id': 'best_sellers', 'name': 'best_sellers'.tr()},
    {'id': 'sales', 'name': 'sales'.tr()},
  ];
  Set<String> _selectedCollections = {};

  // Rating
  double? _minRating;

  @override
  void initState() {
    super.initState();
    _loadInitialFilters();
  }

  void _loadInitialFilters() {
    if (widget.initialFilters.containsKey('sizes')) {
      _selectedSizes = Set<String>.from(widget.initialFilters['sizes']);
    }
    if (widget.initialFilters.containsKey('availability')) {
      _availability = widget.initialFilters['availability'];
    }
    if (widget.initialFilters.containsKey('categories')) {
      _selectedCategories = Set<String>.from(widget.initialFilters['categories']);
    }
    if (widget.initialFilters.containsKey('colors')) {
      _selectedColors = Set<String>.from(widget.initialFilters['colors']);
    }
    if (widget.initialFilters.containsKey('minPrice')) {
      _minPrice = widget.initialFilters['minPrice'];
    }
    if (widget.initialFilters.containsKey('maxPrice')) {
      _maxPrice = widget.initialFilters['maxPrice'];
    }
    if (widget.initialFilters.containsKey('collections')) {
      _selectedCollections = Set<String>.from(widget.initialFilters['collections']);
    }
    if (widget.initialFilters.containsKey('minRating')) {
      _minRating = widget.initialFilters['minRating'];
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedSizes.clear();
      _availability = null;
      _selectedCategories.clear();
      _selectedColors.clear();
      _minPrice = 0;
      _maxPrice = 2000;
      _selectedCollections.clear();
      _minRating = null;
    });
    widget.onReset();
  }

  void _applyFilters() {
    final filters = {
      'sizes': _selectedSizes.toList(),
      'availability': _availability,
      'categories': _selectedCategories.toList(),
      'colors': _selectedColors.toList(),
      'minPrice': _minPrice,
      'maxPrice': _maxPrice,
      'collections': _selectedCollections.toList(),
      'minRating': _minRating,
    };
    widget.onApplyFilters(filters);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // Responsive width: 85% on mobile, max 400px on desktop
    final drawerWidth = screenWidth < 600 ? screenWidth * 0.85 : 400.0;
    
    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Drawer(
        width: drawerWidth,
        backgroundColor: AppTheme.darkGray,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            bottomLeft: Radius.circular(20),
          ),
        ),
        child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlack,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.primaryGold.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'filters'.tr(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryWhite,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.primaryWhite),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Filters Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Size Filter
                    _buildSectionTitle('size'.tr()),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sizes.map((size) {
                        final isSelected = _selectedSizes.contains(size);
                        return FilterChip(
                          label: Text(size),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedSizes.add(size);
                              } else {
                                _selectedSizes.remove(size);
                              }
                            });
                          },
                          selectedColor: AppTheme.primaryGold,
                          backgroundColor: AppTheme.mediumGray,
                          labelStyle: TextStyle(
                            color: isSelected ? AppTheme.primaryBlack : AppTheme.primaryWhite,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontFamily: AppTheme.fontFamily,
                          ),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                            width: 1.5,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),

                    // Availability Filter
                    _buildSectionTitle('availability'.tr()),
                    const SizedBox(height: 12),
                    Column(
                      children: [
                        RadioListTile<String>(
                          title: Text(
                            'in_stock'.tr(),
                            style: const TextStyle(
                              color: AppTheme.primaryWhite,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                          value: 'in_stock',
                          groupValue: _availability,
                          onChanged: (value) {
                            setState(() {
                              _availability = value;
                            });
                          },
                          activeColor: AppTheme.primaryGold,
                          contentPadding: EdgeInsets.zero,
                        ),
                        RadioListTile<String>(
                          title: Text(
                            'out_of_stock'.tr(),
                            style: const TextStyle(
                              color: AppTheme.primaryWhite,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                          value: 'out_of_stock',
                          groupValue: _availability,
                          onChanged: (value) {
                            setState(() {
                              _availability = value;
                            });
                          },
                          activeColor: AppTheme.primaryGold,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Category Filter
                    _buildSectionTitle('categories'.tr()),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((category) {
                        final isSelected = _selectedCategories.contains(category['id']);
                        return FilterChip(
                          label: Text(category['name']!),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedCategories.add(category['id']!);
                              } else {
                                _selectedCategories.remove(category['id']!);
                              }
                            });
                          },
                          selectedColor: AppTheme.primaryGold,
                          backgroundColor: AppTheme.mediumGray,
                          labelStyle: TextStyle(
                            color: isSelected ? AppTheme.primaryBlack : AppTheme.primaryWhite,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontFamily: AppTheme.fontFamily,
                          ),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                            width: 1.5,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),

                    // Colors Filter
                    _buildSectionTitle('color'.tr()),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _colors.map((colorData) {
                        final isSelected = _selectedColors.contains(colorData['name']);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedColors.remove(colorData['name']);
                              } else {
                                _selectedColors.add(colorData['name']);
                              }
                            });
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorData['color'] as Color,
                              border: Border.all(
                                color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                                width: isSelected ? 3 : 2,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.primaryGold.withOpacity(0.5),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    color: AppTheme.primaryBlack,
                                    size: 24,
                                  )
                                : null,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),

                    // Price Range
                    _buildSectionTitle('price'.tr()),
                    const SizedBox(height: 12),
                    RangeSlider(
                      values: RangeValues(_minPrice, _maxPrice),
                      min: 0,
                      max: 2000,
                      divisions: 40,
                      labels: RangeLabels(
                        '₪${_minPrice.toStringAsFixed(0)}',
                        '₪${_maxPrice.toStringAsFixed(0)}',
                      ),
                      activeColor: AppTheme.primaryGold,
                      inactiveColor: AppTheme.mediumGray,
                      onChanged: (values) {
                        setState(() {
                          _minPrice = values.start;
                          _maxPrice = values.end;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '₪${_minPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.textGray,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        Text(
                          '₪${_maxPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.textGray,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Collections
                    _buildSectionTitle('collections'.tr()),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _collections.map((collection) {
                        final isSelected = _selectedCollections.contains(collection['id']);
                        return FilterChip(
                          label: Text(collection['name']!),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedCollections.add(collection['id']!);
                              } else {
                                _selectedCollections.remove(collection['id']!);
                              }
                            });
                          },
                          selectedColor: AppTheme.primaryGold,
                          backgroundColor: AppTheme.mediumGray,
                          labelStyle: TextStyle(
                            color: isSelected ? AppTheme.primaryBlack : AppTheme.primaryWhite,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontFamily: AppTheme.fontFamily,
                          ),
                          side: BorderSide(
                            color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                            width: 1.5,
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),

                    // Rating
                    _buildSectionTitle('rating'.tr()),
                    const SizedBox(height: 12),
                    Row(
                      children: List.generate(5, (index) {
                        final rating = index + 1;
                        final isSelected = _minRating != null && rating <= _minRating!;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _minRating = isSelected ? null : rating.toDouble();
                            });
                          },
                          child: Icon(
                            Icons.star,
                            color: isSelected ? AppTheme.primaryGold : AppTheme.mediumGray,
                            size: 32,
                          ),
                        );
                      }),
                    ),
                    if (_minRating != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${_minRating!.toStringAsFixed(0)} ${'rating'.tr()} ${'and_up'.tr()}',
                          style: const TextStyle(
                            color: AppTheme.textGray,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Footer Buttons
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlack,
                border: Border(
                  top: BorderSide(
                    color: AppTheme.primaryGold.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                children: [
                  // Apply Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _applyFilters,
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
                        'apply_filters'.tr(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Reset Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _resetFilters,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primaryGold, width: 2),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'reset'.tr(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryWhite,
        fontFamily: AppTheme.fontFamily,
      ),
    );
  }
}
