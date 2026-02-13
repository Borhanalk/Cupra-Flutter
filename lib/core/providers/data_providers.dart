import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/supabase_data_service.dart';

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return await SupabaseDataService.getCategories();
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  return await SupabaseDataService.getProducts();
});

final featuredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider);
  return products.when(
    data: (products) => products.where((p) => p.isFeatured).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

final newArrivalsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider);
  return products.when(
    data: (products) => products.where((p) => p.isNewArrival).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

final productsByCategoryProvider =
    Provider.family<List<Product>, String>((ref, categoryId) {
  final products = ref.watch(productsProvider);
  return products.when(
    data: (products) => products.where((p) => p.categoryId == categoryId).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

final productByIdProvider = Provider.family<Product?, String>((ref, productId) {
  final products = ref.watch(productsProvider);
  return products.when(
    data: (products) {
      try {
        return products.firstWhere(
          (p) => p.id == productId,
          orElse: () => throw Exception('Product not found'),
        );
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
