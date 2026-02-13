import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/widgets/app_layout.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return AppLayout(
      title: 'my_account'.tr(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // User Profile Card
            Card(
              color: AppTheme.darkGray,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGold,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryGold.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 50,
                        color: AppTheme.primaryBlack,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      authState.email ?? 'User',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryWhite,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      authState.email ?? '',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textGray,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // User Details Section
            Card(
              color: AppTheme.darkGray,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.person_outline,
                      color: AppTheme.primaryGold,
                    ),
                    title: Text(
                      'user_details'.tr(),
                      style: const TextStyle(
                        color: AppTheme.primaryWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_left,
                      color: AppTheme.textGray,
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('user_details_placeholder'.tr()),
                          backgroundColor: AppTheme.primaryGold,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  const Divider(color: AppTheme.mediumGray, height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.primaryGold,
                    ),
                    title: Text(
                      'addresses'.tr(),
                      style: const TextStyle(
                        color: AppTheme.primaryWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_left,
                      color: AppTheme.textGray,
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('addresses_placeholder'.tr()),
                          backgroundColor: AppTheme.primaryGold,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Orders Section
            Card(
              color: AppTheme.darkGray,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.shopping_bag_outlined,
                  color: AppTheme.primaryGold,
                ),
                title: Text(
                  'my_orders'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_left,
                  color: AppTheme.textGray,
                ),
                onTap: () => context.push('/orders'),
              ),
            ),

            const SizedBox(height: 16),

            // Cart Section
            Card(
              color: AppTheme.darkGray,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(
                  Icons.shopping_cart_outlined,
                  color: AppTheme.primaryGold,
                ),
                title: Text(
                  'cart'.tr(),
                  style: const TextStyle(
                    color: AppTheme.primaryWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_left,
                  color: AppTheme.textGray,
                ),
                onTap: () => context.push('/cart'),
              ),
            ),

            const SizedBox(height: 24),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: AppTheme.darkGray,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: Text(
                        'logout'.tr(),
                        style: const TextStyle(
                          color: AppTheme.primaryWhite,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      content: Text(
                        'sure_logout'.tr(),
                        style: const TextStyle(
                          color: AppTheme.textLightGray,
                          fontSize: 16,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'cancel'.tr(),
                            style: const TextStyle(
                              color: AppTheme.textGray,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            ref.read(authProvider.notifier).logout();
                            Navigator.pop(context);
                            context.go('/login');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: AppTheme.primaryWhite,
                          ),
                          child: Text(
                            'logout'.tr(),
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'logout'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
