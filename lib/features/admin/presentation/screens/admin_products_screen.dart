import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/providers/data_providers.dart';
import '../../../../core/models/product.dart';
import '../../../../core/models/category.dart';
import '../../../../core/services/supabase_data_service.dart';
import '../../../../core/widgets/toast_message.dart';
import '../widgets/product_form_dialog.dart';

class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final categories = ref.watch(categoriesProvider);

    return AdminLayout(
      title: 'products_management'.tr(),
      searchController: _searchController,
      child: products.when(
        data: (productsList) {
          var filteredProducts = productsList;
          
          if (_searchController.text.isNotEmpty) {
            filteredProducts = productsList.where((p) {
              return p.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
                  p.description.toLowerCase().contains(_searchController.text.toLowerCase());
            }).toList();
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showAddEditProductDialog(context, null, categories),
                      icon: const Icon(Icons.add),
                      label: Text('add_product'.tr()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGold,
                        foregroundColor: AppTheme.primaryBlack,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          return Card(
                            color: AppTheme.darkGray,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CachedNetworkImage(
                                  imageUrl: product.images.first,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    width: 60,
                                    height: 60,
                                    color: AppTheme.primaryBlack,
                                  ),
                                ),
                              ),
                              title: Text(
                                product.name,
                                style: const TextStyle(
                                  color: AppTheme.primaryWhite,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                              subtitle: Text(
                                '₪${product.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: AppTheme.primaryGold,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: AppTheme.primaryGold),
                                    onPressed: () => _showAddEditProductDialog(
                                      context,
                                      product,
                                      categories,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _showDeleteDialog(context, product),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGold),
          ),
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
                'Error loading products',
                style: const TextStyle(
                  color: AppTheme.textGray,
                  fontSize: 18,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddEditProductDialog(
    BuildContext context,
    Product? product,
    AsyncValue<List<Category>> categories,
  ) {
    categories.whenData((categoriesList) {
      showDialog(
        context: context,
        builder: (context) => ProductFormDialog(
          product: product,
          categories: categoriesList,
        ),
      );
    });
  }

  void _showDeleteDialog(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGray,
        title: Text(
          'delete_product'.tr(),
          style: const TextStyle(color: AppTheme.primaryWhite),
        ),
        content: Text(
          'confirm_delete_product'.tr().replaceAll('{name}', product.name),
          style: const TextStyle(color: AppTheme.textGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await SupabaseDataService.deleteProduct(product.id);
                if (context.mounted) {
                  ToastMessage.showSuccess(context, 'Product deleted successfully');
                  Navigator.pop(context);
                  ref.invalidate(productsProvider);
                }
              } catch (e) {
                if (context.mounted) {
                  ToastMessage.showError(context, 'Error deleting product');
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('delete'.tr()),
          ),
        ],
      ),
    );
  }
}
