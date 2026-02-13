import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/product.dart';
import '../../../../core/models/category.dart';
import '../../../../core/services/supabase_data_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/toast_message.dart';

class ProductFormDialog extends ConsumerStatefulWidget {
  final Product? product;
  final List<Category> categories;

  const ProductFormDialog({
    super.key,
    this.product,
    required this.categories,
  });

  @override
  ConsumerState<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends ConsumerState<ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountController = TextEditingController();
  final _stockController = TextEditingController();
  
  String? _selectedCategoryId;
  List<String> _selectedSizes = [];
  List<String> _selectedColors = [];
  List<String> _images = [];
  bool _isNew = false;
  bool _isBestSeller = false;
  bool _isSale = false;
  bool _isLoading = false;

  final List<String> _availableSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  final List<String> _availableColors = ['Black', 'White', 'Gray', 'Beige', 'Navy'];

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toStringAsFixed(0);
      _discountController.text = '0';
      _stockController.text = '10';
      _selectedCategoryId = widget.product!.categoryId;
      _selectedSizes = List.from(widget.product!.sizes);
      _selectedColors = List.from(widget.product!.colors);
      _images = List.from(widget.product!.images);
    } else {
      _selectedSizes = ['M', 'L'];
      _selectedColors = ['Black'];
      _images = [];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Additional business logic validation
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      ToastMessage.showError(context, 'category_required'.tr());
      return;
    }

    if (_images.isEmpty) {
      ToastMessage.showError(context, 'at_least_one_image'.tr());
      return;
    }

    if (_selectedSizes.isEmpty) {
      ToastMessage.showError(context, 'at_least_one_size'.tr());
      return;
    }

    if (_selectedColors.isEmpty) {
      ToastMessage.showError(context, 'at_least_one_color'.tr());
      return;
    }

    final price = double.tryParse(_priceController.text.trim());
    final discount = double.tryParse(_discountController.text.trim()) ?? 0;
    // Stock is validated in the form field validator

    if (price == null || price <= 0) {
      ToastMessage.showError(context, 'must_be_positive'.tr());
      return;
    }

    // Validate final price after discount
    final finalPrice = Validators.calculateFinalPrice(price, discount);
    if (finalPrice == null || finalPrice < 0) {
      ToastMessage.showError(context, 'discount_cannot_be_negative'.tr());
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final product = Product(
        id: widget.product?.id ?? '',
        name: _nameController.text.trim(),
        nameAr: _nameController.text.trim(),
        nameHe: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        descriptionAr: _descriptionController.text.trim(),
        descriptionHe: _descriptionController.text.trim(),
        price: price!,
        images: _images,
        categoryId: _selectedCategoryId!,
        sizes: _selectedSizes,
        colors: _selectedColors,
        rating: 0,
        reviewCount: 0,
        isFeatured: _isBestSeller,
        isNewArrival: _isNew,
      );
      if (widget.product == null) {
        await SupabaseDataService.insertProduct(product);
      } else {
        await SupabaseDataService.updateProduct(product);
      }

      if (mounted) {
        ToastMessage.showSuccess(context, widget.product == null ? 'Product added successfully' : 'Product updated successfully');
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ToastMessage.showError(context, 'Error saving product');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.darkGray,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.primaryGold.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      widget.product == null ? 'add_product'.tr() : 'edit_product'.tr(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryWhite,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.textGray),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Form Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'product_name'.tr(),
                          labelStyle: const TextStyle(color: AppTheme.textGray),
                          filled: true,
                          fillColor: AppTheme.primaryBlack,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.primaryGold, width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.red, width: 2),
                          ),
                        ),
                        style: const TextStyle(color: AppTheme.primaryWhite),
                        validator: Validators.productName,
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'product_description'.tr(),
                          labelStyle: const TextStyle(color: AppTheme.textGray),
                          filled: true,
                          fillColor: AppTheme.primaryBlack,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.primaryGold, width: 2),
                          ),
                        ),
                        style: const TextStyle(color: AppTheme.primaryWhite),
                        validator: (value) => Validators.required(value, fieldName: 'Description'),
                      ),
                      const SizedBox(height: 16),

                      // Price and Discount Row
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: '${'price'.tr()} (₪)',
                                labelStyle: const TextStyle(color: AppTheme.textGray),
                                filled: true,
                                fillColor: AppTheme.primaryBlack,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.mediumGray),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.mediumGray),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.primaryGold, width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red, width: 2),
                                ),
                              ),
                              style: const TextStyle(color: AppTheme.primaryWhite),
                              validator: (value) => Validators.priceRange(value),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _discountController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'discount_percent'.tr(),
                                labelStyle: const TextStyle(color: AppTheme.textGray),
                                filled: true,
                                fillColor: AppTheme.primaryBlack,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.mediumGray),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.mediumGray),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppTheme.primaryGold, width: 2),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red, width: 2),
                                ),
                              ),
                              style: const TextStyle(color: AppTheme.primaryWhite),
                              validator: Validators.discount,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Stock
                      TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'stock'.tr(),
                          labelStyle: const TextStyle(color: AppTheme.textGray),
                          filled: true,
                          fillColor: AppTheme.primaryBlack,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.primaryGold, width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.red, width: 2),
                          ),
                        ),
                        style: const TextStyle(color: AppTheme.primaryWhite),
                        validator: Validators.stock,
                      ),
                      const SizedBox(height: 16),

                      // Category
                      DropdownButtonFormField<String>(
                        value: _selectedCategoryId,
                        decoration: InputDecoration(
                          labelText: 'select_category'.tr(),
                          labelStyle: const TextStyle(color: AppTheme.textGray),
                          filled: true,
                          fillColor: AppTheme.primaryBlack,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.mediumGray),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.primaryGold, width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Colors.red, width: 2),
                          ),
                        ),
                        dropdownColor: AppTheme.darkGray,
                        style: const TextStyle(color: AppTheme.primaryWhite),
                        items: widget.categories.map((category) {
                          return DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategoryId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'category_required'.tr();
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Sizes
                      Text(
                        'sizes'.tr(),
                        style: const TextStyle(
                          color: AppTheme.primaryWhite,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _availableSizes.map((size) {
                          return FilterChip(
                            label: Text(size),
                            selected: _selectedSizes.contains(size),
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
                            checkmarkColor: AppTheme.primaryBlack,
                          );
                        }).toList(),
                      ),
                      if (_selectedSizes.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'at_least_one_size'.tr(),
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Colors
                      Text(
                        'colors'.tr(),
                        style: const TextStyle(
                          color: AppTheme.primaryWhite,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _availableColors.map((color) {
                          return FilterChip(
                            label: Text(color),
                            selected: _selectedColors.contains(color),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedColors.add(color);
                                } else {
                                  _selectedColors.remove(color);
                                }
                              });
                            },
                            selectedColor: AppTheme.primaryGold,
                            checkmarkColor: AppTheme.primaryBlack,
                          );
                        }).toList(),
                      ),
                      if (_selectedColors.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'at_least_one_color'.tr(),
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Flags
                      Row(
                        children: [
                          Checkbox(
                            value: _isNew,
                            onChanged: (value) {
                              setState(() {
                                _isNew = value ?? false;
                              });
                            },
                            activeColor: AppTheme.primaryGold,
                          ),
                          Text('is_new'.tr(), style: const TextStyle(color: AppTheme.primaryWhite)),
                          const SizedBox(width: 16),
                          Checkbox(
                            value: _isBestSeller,
                            onChanged: (value) {
                              setState(() {
                                _isBestSeller = value ?? false;
                              });
                            },
                            activeColor: AppTheme.primaryGold,
                          ),
                          Text('is_best_seller'.tr(), style: const TextStyle(color: AppTheme.primaryWhite)),
                          const SizedBox(width: 16),
                          Checkbox(
                            value: _isSale,
                            onChanged: (value) {
                              setState(() {
                                _isSale = value ?? false;
                              });
                            },
                            activeColor: AppTheme.primaryGold,
                          ),
                          Text('is_sale'.tr(), style: const TextStyle(color: AppTheme.primaryWhite)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Images (placeholder)
                      Text(
                        'images'.tr(),
                        style: const TextStyle(
                          color: AppTheme.primaryWhite,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          // TODO: Implement image upload
                          ToastMessage.showInfo(context, 'Image upload feature coming soon');
                        },
                        icon: const Icon(Icons.upload, color: AppTheme.primaryGold),
                        label: Text('upload_images'.tr()),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppTheme.primaryGold),
                        ),
                      ),
                      if (_images.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'at_least_one_image'.tr(),
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Footer Buttons
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.primaryGold.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      child: Text('cancel'.tr()),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGold,
                        foregroundColor: AppTheme.primaryBlack,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlack),
                              ),
                            )
                          : Text('save'.tr()),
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
}
