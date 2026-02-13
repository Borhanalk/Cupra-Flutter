import 'package:easy_localization/easy_localization.dart';

class Validators {
  // Required field
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
          ? 'required_field'.tr().replaceAll('{field}', fieldName)
          : 'required_field'.tr();
    }
    return null;
  }

  // Minimum length
  static String? minLength(String? value, int min, {String? fieldName}) {
    if (value == null || value.trim().length < min) {
      return 'min_length'.tr().replaceAll('{min}', min.toString());
    }
    return null;
  }

  // Email validation
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'invalid_email'.tr();
    }
    return null;
  }

  // Phone validation (Israeli format)
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final phoneRegex = RegExp(r'^0[2-9]\d{7,8}$');
    final cleanPhone = value.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (!phoneRegex.hasMatch(cleanPhone)) {
      return 'invalid_phone'.tr();
    }
    return null;
  }

  // Positive number (not negative, not zero)
  static String? positiveNumber(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final num = double.tryParse(value.trim());
    if (num == null) {
      return 'invalid_number'.tr();
    }
    if (num <= 0) {
      return 'must_be_positive'.tr();
    }
    return null;
  }

  // Non-negative number (can be zero)
  static String? nonNegativeNumber(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final num = double.tryParse(value.trim());
    if (num == null) {
      return 'invalid_number'.tr();
    }
    if (num < 0) {
      return 'cannot_be_negative'.tr();
    }
    return null;
  }

  // Price range validation
  static String? priceRange(String? value, {double min = 10, double max = 5000}) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final num = double.tryParse(value.trim());
    if (num == null) {
      return 'invalid_number'.tr();
    }
    if (num < min || num > max) {
      return 'price_range'.tr().replaceAll('{min}', min.toString()).replaceAll('{max}', max.toString());
    }
    return null;
  }

  // Discount validation (0-100)
  static String? discount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Discount is optional
    }
    final num = double.tryParse(value.trim());
    if (num == null) {
      return 'invalid_number'.tr();
    }
    if (num < 0) {
      return 'discount_cannot_be_negative'.tr();
    }
    if (num >= 100) {
      return 'discount_max_100'.tr();
    }
    return null;
  }

  // Stock validation
  static String? stock(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final num = int.tryParse(value.trim());
    if (num == null) {
      return 'invalid_number'.tr();
    }
    if (num < 0) {
      return 'stock_cannot_be_negative'.tr();
    }
    return null;
  }

  // Quantity validation (must be > 0)
  static String? quantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final num = int.tryParse(value.trim());
    if (num == null) {
      return 'invalid_number'.tr();
    }
    if (num <= 0) {
      return 'quantity_invalid'.tr();
    }
    return null;
  }

  // Validate quantity against stock
  static String? quantityAgainstStock(int quantity, int availableStock) {
    if (quantity <= 0) {
      return 'quantity_invalid'.tr();
    }
    if (quantity > availableStock) {
      return 'insufficient_stock'.tr();
    }
    return null;
  }

  // Product name validation
  static String? productName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    if (value.trim().length < 3) {
      return 'product_name_min_length'.tr();
    }
    return null;
  }

  // Category name validation
  static String? categoryName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    if (value.trim().length < 2) {
      return 'category_name_min_length'.tr();
    }
    return null;
  }

  // Postal code validation (Israeli)
  static String? postalCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'required_field'.tr();
    }
    final code = value.trim();
    if (code.length != 7 || !RegExp(r'^\d{7}$').hasMatch(code)) {
      return 'invalid_postal_code'.tr();
    }
    return null;
  }

  // Validate final price after discount
  static double? calculateFinalPrice(double price, double discount) {
    if (price < 0 || discount < 0 || discount >= 100) {
      return null;
    }
    final finalPrice = price - (price * discount / 100);
    return finalPrice >= 0 ? finalPrice : null;
  }
}
