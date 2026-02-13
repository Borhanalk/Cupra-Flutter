import 'dart:convert';
import 'dart:io';

import 'package:supabase/supabase.dart';

const supabaseUrl = "https://mzdmhxkvrgvahnqsshnz.supabase.co";
const supabaseAnonKey = "sb_publishable_G22MqjhtsHUId8N7fI3iwg_cGMnKEdf";

Future<void> main() async {
  final supabase = SupabaseClient(supabaseUrl, supabaseAnonKey);

  print("✅ Starting import...");

  // 1) Read categories.json
  final categoriesFile = File("assets/data/categories.json");
  final categoriesJson =
      jsonDecode(await categoriesFile.readAsString()) as List<dynamic>;

  // Insert categories (upsert)
  for (final c in categoriesJson) {
    final name = (c["name"] ?? c["name_he"] ?? "").toString().trim();
    final slug = (c["slug"] ?? name.toLowerCase().replaceAll(" ", "-"))
        .toString()
        .trim();

    if (name.isEmpty) continue;

    await supabase.from("categories").upsert({
      "name_he": name,
      "slug": slug,
    });
  }

  print("✅ Categories imported.");

  // Build category map slug -> id
  final cats = await supabase.from("categories").select("id,slug");
  final Map<String, String> catMap = {};
  for (final row in cats) {
    catMap[row["slug"].toString()] = row["id"].toString();
  }

  // 2) Read products.json
  final productsFile = File("assets/data/products.json");
  final productsJson =
      jsonDecode(await productsFile.readAsString()) as List<dynamic>;

  for (final p in productsJson) {
    final name = (p["name"] ?? p["name_he"] ?? "Product").toString().trim();
    final desc = (p["description"] ?? p["description_he"] ?? "")
        .toString()
        .trim();

    final priceRaw = p["price"] ?? 0;
    final price = double.tryParse(priceRaw.toString()) ?? 0;

    if (price <= 0) {
      print("⚠️ Skipping product '$name' due to invalid price: $price");
      continue;
    }

    final discount = int.tryParse((p["discount_percent"] ?? p["discount"] ?? 0).toString()) ?? 0;
    final isNew = (p["is_new"] ?? p["isNew"] ?? false) == true;
    final isOnSale = (p["is_on_sale"] ?? p["isOnSale"] ?? false) == true;

    // category mapping
    final categorySlug = (p["category_slug"] ??
            p["categorySlug"] ??
            p["category"] ??
            "")
        .toString()
        .trim()
        .toLowerCase();

    final categoryId = catMap[categorySlug];

    // Insert product and return id
    final inserted = await supabase.from("products").insert({
      "name_he": name,
      "description_he": desc,
      "price": price,
      "discount_percent": discount.clamp(0, 99),
      "is_new": isNew,
      "is_on_sale": isOnSale,
      "category_id": categoryId,
    }).select("id");

    final productId = inserted.first["id"].toString();

    // Insert images (if exist)
    final images = (p["images"] ?? p["imageUrls"] ?? p["image_url"] ?? []);
    if (images is List) {
      int i = 0;
      for (final imgUrl in images) {
        final url = imgUrl.toString().trim();
        if (url.isEmpty) continue;
        await supabase.from("product_images").insert({
          "product_id": productId,
          "image_url": url,
          "sort_order": i,
        });
        i++;
      }
    } else if (images is String && images.trim().isNotEmpty) {
      await supabase.from("product_images").insert({
        "product_id": productId,
        "image_url": images.trim(),
        "sort_order": 0,
      });
    }

    print("✅ Imported: $name");
  }

  print("🎉 Import completed successfully!");
}
