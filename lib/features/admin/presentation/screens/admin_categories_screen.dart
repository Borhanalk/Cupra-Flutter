import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/providers/data_providers.dart';
import '../../../../core/models/category.dart';
import '../../../../core/services/supabase_data_service.dart';
import '../../../../core/widgets/toast_message.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../widgets/category_form_dialog.dart';

class AdminCategoriesScreen extends ConsumerWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);

    return AdminLayout(
      title: 'categories_management'.tr(),
      child: categories.when(
        data: (categoriesList) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showAddEditCategoryDialog(context, ref, null),
                      icon: const Icon(Icons.add),
                      label: Text('add_category'.tr()),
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
                child: GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: categoriesList.length,
                  itemBuilder: (context, index) {
                    final category = categoriesList[index];
                    return Card(
                      color: AppTheme.darkGray,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: category.imageUrl,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: AppTheme.primaryBlack,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                Text(
                                  category.name,
                                  style: const TextStyle(
                                    color: AppTheme.primaryWhite,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: AppTheme.fontFamily,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: AppTheme.primaryGold, size: 20),
                                      onPressed: () => _showAddEditCategoryDialog(context, ref, category),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                                      onPressed: () => _showDeleteCategoryDialog(context, ref, category),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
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
                'Error loading categories',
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

  void _showAddEditCategoryDialog(BuildContext context, WidgetRef ref, Category? category) {
    final categories = ref.read(categoriesProvider);
    categories.whenData((categoriesList) {
      showDialog(
        context: context,
        builder: (context) => CategoryFormDialog(
          category: category,
          existingCategories: categoriesList,
        ),
      );
    });
  }

  void _showDeleteCategoryDialog(BuildContext context, WidgetRef ref, Category category) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'delete_category'.tr(),
      message: 'confirm_delete_category'.tr().replaceAll('{name}', category.name),
      confirmText: 'delete'.tr(),
      confirmColor: Colors.red,
    );

    if (confirmed) {
      try {
        await SupabaseDataService.deleteCategory(category.id);
        if (context.mounted) {
          ToastMessage.showSuccess(context, 'Category deleted successfully');
          ref.invalidate(categoriesProvider);
        }
      } catch (e) {
        if (context.mounted) {
          ToastMessage.showError(context, 'Error deleting category');
        }
      }
    }
  }
}
