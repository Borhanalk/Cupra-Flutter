import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/models/category.dart';
import '../../../../core/services/supabase_data_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/toast_message.dart';

class CategoryFormDialog extends ConsumerStatefulWidget {
  final Category? category;
  final List<Category> existingCategories;

  const CategoryFormDialog({
    super.key,
    this.category,
    required this.existingCategories,
  });

  @override
  ConsumerState<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _imageUrl = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameController.text = widget.category!.name;
      _imageUrl = widget.category!.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveCategory() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final categoryName = _nameController.text.trim();

    // Check for duplicate categories (case-insensitive)
    final duplicate = widget.existingCategories.any((cat) {
      if (widget.category != null && cat.id == widget.category!.id) {
        return false; // Same category, skip
      }
      return cat.name.toLowerCase() == categoryName.toLowerCase();
    });

    if (duplicate) {
      ToastMessage.showError(context, 'duplicate_category'.tr());
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final category = Category(
        id: widget.category?.id ?? '',
        name: categoryName,
        nameAr: categoryName,
        nameHe: categoryName,
        imageUrl: _imageUrl.trim(),
      );
      if (widget.category == null) {
        await SupabaseDataService.insertCategory(category);
      } else {
        await SupabaseDataService.updateCategory(category);
      }

      if (mounted) {
        ToastMessage.showSuccess(
          context,
          widget.category == null ? 'Category added successfully' : 'Category updated successfully',
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ToastMessage.showError(context, 'Error saving category');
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
        constraints: const BoxConstraints(maxWidth: 500),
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
                      widget.category == null ? 'add_category'.tr() : 'edit_category'.tr(),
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
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Name
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'category_name'.tr(),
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
                      validator: Validators.categoryName,
                    ),
                    const SizedBox(height: 16),

                    // Image URL (placeholder for image upload)
                    TextFormField(
                      initialValue: _imageUrl,
                      onChanged: (value) => _imageUrl = value,
                      decoration: InputDecoration(
                        labelText: 'Category image (URL)',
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
                  ],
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
                      onPressed: _isLoading ? null : _saveCategory,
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
