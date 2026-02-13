import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/providers/orders_provider.dart';
import '../../../../core/widgets/app_layout.dart';
import '../../../../core/widgets/toast_message.dart';
import '../../../../core/utils/validators.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _streetController = TextEditingController();
  final _houseNumberController = TextEditingController();
  final _postalCodeController = TextEditingController();

  String _selectedShippingMethod = 'standard'; // standard, express
  String _selectedPaymentMethod = 'credit_card'; // credit_card, paypal
  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _streetController.dispose();
    _houseNumberController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  void _placeOrder() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate cart
    final cartItems = ref.read(cartProvider);
    final cartValidationError = ref.read(cartProvider.notifier).validateCartForCheckout();
    
    if (cartValidationError != null) {
      ToastMessage.showError(context, cartValidationError);
      return;
    }

    if (cartItems.isEmpty) {
      ToastMessage.showError(context, 'empty_cart_checkout'.tr());
      return;
    }

    // Validate total (should never be negative)
    final subtotal = ref.read(cartTotalProvider);
    final shipping = _selectedShippingMethod == 'express' ? 100.0 : 50.0;
    final discount = 0.0;
    final total = subtotal + shipping - discount;

    if (total <= 0) {
      ToastMessage.showError(context, 'Invalid order total');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final address =
          '${_streetController.text.trim()} ${_houseNumberController.text.trim()}, ${_cityController.text.trim()}, ${_postalCodeController.text.trim()}';
      final userId = ref.read(authProvider).userId;

      await ref.read(ordersProvider.notifier).addOrder(
            cartItems,
            address,
            _selectedPaymentMethod == 'credit_card' ? 'credit_card'.tr() : 'paypal'.tr(),
            shipping: shipping,
            discount: discount,
            userId: userId,
          );

      ref.read(cartProvider.notifier).clearCart();

      if (mounted) {
        ToastMessage.showSuccess(
          context,
          'Order placed successfully!',
        );

        context.go('/orders');
      }
    } catch (e) {
      if (mounted) {
        ToastMessage.showError(context, 'Error placing order');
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
    final cartItems = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final shipping = _selectedShippingMethod == 'express' ? 100.0 : 50.0;
    final discount = 0.0;
    final total = subtotal + shipping - discount;

    if (cartItems.isEmpty) {
      return AppLayout(
        title: 'checkout_page'.tr(),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 100,
                color: AppTheme.textGray,
              ),
              const SizedBox(height: 24),
              Text(
                'empty_cart'.tr(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textGray,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: AppTheme.primaryBlack,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text(
                  'continue_shopping'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppLayout(
      title: 'checkout_page'.tr(),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Details Section
              const Text(
                'Customer details',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryWhite,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _fullNameController,
                style: const TextStyle(color: AppTheme.primaryWhite),
                decoration: InputDecoration(
                  labelText: 'full_name'.tr(),
                  labelStyle: const TextStyle(color: AppTheme.textGray),
                  filled: true,
                  fillColor: AppTheme.darkGray,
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
                validator: (value) => Validators.minLength(value, 2, fieldName: 'Full name'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                style: const TextStyle(color: AppTheme.primaryWhite),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'phone'.tr(),
                  labelStyle: const TextStyle(color: AppTheme.textGray),
                  filled: true,
                  fillColor: AppTheme.darkGray,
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
                validator: Validators.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                style: const TextStyle(color: AppTheme.primaryWhite),
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'email'.tr(),
                  labelStyle: const TextStyle(color: AppTheme.textGray),
                  filled: true,
                  fillColor: AppTheme.darkGray,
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
                validator: Validators.email,
              ),

              const SizedBox(height: 32),

              // Address Section
              Text(
                'shipping_address'.tr(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryWhite,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _cityController,
                style: const TextStyle(color: AppTheme.primaryWhite),
                decoration: InputDecoration(
                  labelText: 'city'.tr(),
                  labelStyle: const TextStyle(color: AppTheme.textGray),
                  filled: true,
                  fillColor: AppTheme.darkGray,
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
                validator: (value) => Validators.required(value, fieldName: 'City'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _streetController,
                      style: const TextStyle(color: AppTheme.primaryWhite),
                      decoration: InputDecoration(
                        labelText: 'street'.tr(),
                        labelStyle: const TextStyle(color: AppTheme.textGray),
                        filled: true,
                        fillColor: AppTheme.darkGray,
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
                      validator: (value) => Validators.required(value, fieldName: 'Street'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _houseNumberController,
                      style: const TextStyle(color: AppTheme.primaryWhite),
                      decoration: InputDecoration(
                        labelText: 'house_number'.tr(),
                        labelStyle: const TextStyle(color: AppTheme.textGray),
                        filled: true,
                        fillColor: AppTheme.darkGray,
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
                      validator: (value) => Validators.required(value, fieldName: 'House number'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _postalCodeController,
                style: const TextStyle(color: AppTheme.primaryWhite),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'postal_code'.tr(),
                  labelStyle: const TextStyle(color: AppTheme.textGray),
                  filled: true,
                  fillColor: AppTheme.darkGray,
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
                validator: Validators.postalCode,
              ),

              const SizedBox(height: 32),

              // Shipping Method
              Text(
                'shipping_method'.tr(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryWhite,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              const SizedBox(height: 16),
              RadioListTile<String>(
                title: const Text(
                  'Standard shipping - ₪50',
                  style: TextStyle(
                    color: AppTheme.primaryWhite,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                value: 'standard',
                groupValue: _selectedShippingMethod,
                onChanged: (value) {
                  setState(() {
                    _selectedShippingMethod = value!;
                  });
                },
                activeColor: AppTheme.primaryGold,
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile<String>(
                title: const Text(
                  'Express shipping - ₪100',
                  style: TextStyle(
                    color: AppTheme.primaryWhite,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                value: 'express',
                groupValue: _selectedShippingMethod,
                onChanged: (value) {
                  setState(() {
                    _selectedShippingMethod = value!;
                  });
                },
                activeColor: AppTheme.primaryGold,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 32),

              // Payment Method
              Text(
                'payment_method'.tr(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryWhite,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              const SizedBox(height: 16),
              RadioListTile<String>(
                title: Text(
                  'credit_card'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                subtitle: const Text(
                  '**** **** **** 1234',
                  style: TextStyle(
                    color: AppTheme.textGray,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                value: 'credit_card',
                groupValue: _selectedPaymentMethod,
                onChanged: (value) {
                  setState(() {
                    _selectedPaymentMethod = value!;
                  });
                },
                activeColor: AppTheme.primaryGold,
                contentPadding: EdgeInsets.zero,
              ),
              RadioListTile<String>(
                title: Text(
                  'paypal'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                value: 'paypal',
                groupValue: _selectedPaymentMethod,
                onChanged: (value) {
                  setState(() {
                    _selectedPaymentMethod = value!;
                  });
                },
                activeColor: AppTheme.primaryGold,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 32),

              // Order Summary
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkGray,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryGold.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'subtotal'.tr(),
                          style: const TextStyle(
                            color: AppTheme.textLightGray,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        Text(
                          '₪${subtotal.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.primaryWhite,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'shipping'.tr(),
                          style: const TextStyle(
                            color: AppTheme.textLightGray,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        Text(
                          '₪${shipping.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.primaryWhite,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: AppTheme.mediumGray),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'total'.tr(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryWhite,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        Text(
                          '₪${total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryGold,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Place Order Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _placeOrder,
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
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlack),
                          ),
                        )
                      : Text(
                          'place_order'.tr(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
