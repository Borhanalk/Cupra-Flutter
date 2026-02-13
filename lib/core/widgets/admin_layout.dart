import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_theme.dart';
import '../providers/admin_auth_provider.dart';
import 'confirmation_dialog.dart';

class AdminLayout extends ConsumerWidget {
  final Widget child;
  final String title;
  final TextEditingController? searchController;

  const AdminLayout({
    super.key,
    required this.child,
    required this.title,
    this.searchController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: AppTheme.primaryBlack,
      body: Row(
        children: [
          // Sidebar Navigation
          if (!isMobile)
            Container(
              width: 280,
              color: AppTheme.darkGray,
              child: SafeArea(
                child: Column(
                  children: [
                    // Logo
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppTheme.primaryGold.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                      ),
                      child: const Text(
                        'CUPRA',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGold,
                          fontFamily: AppTheme.fontFamily,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),

                    // Navigation Items
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        children: [
                          _NavItem(
                            icon: Icons.dashboard_outlined,
                            title: 'admin_dashboard'.tr(),
                            route: '/admin/dashboard',
                            isActive: title == 'admin_dashboard'.tr(),
                          ),
                          _NavItem(
                            icon: Icons.inventory_2_outlined,
                            title: 'products_management'.tr(),
                            route: '/admin/products',
                            isActive: title == 'products_management'.tr(),
                          ),
                          _NavItem(
                            icon: Icons.category_outlined,
                            title: 'categories_management'.tr(),
                            route: '/admin/categories',
                            isActive: title == 'categories_management'.tr(),
                          ),
                          _NavItem(
                            icon: Icons.shopping_bag_outlined,
                            title: 'orders_management'.tr(),
                            route: '/admin/orders',
                            isActive: title == 'orders_management'.tr(),
                          ),
                          _NavItem(
                            icon: Icons.local_offer_outlined,
                            title: 'discounts_campaigns'.tr(),
                            route: '/admin/campaigns',
                            isActive: title == 'discounts_campaigns'.tr(),
                          ),
                          _NavItem(
                            icon: Icons.people_outlined,
                            title: 'users_management'.tr(),
                            route: '/admin/users',
                            isActive: title == 'users_management'.tr(),
                          ),
                        ],
                      ),
                    ),

                    // Logout Button
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: AppTheme.primaryGold.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.logout,
                          color: Colors.red,
                        ),
                        title: Text(
                          'logout'.tr(),
                          style: const TextStyle(
                            color: Colors.red,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                        onTap: () async {
                          final confirmed = await ConfirmationDialog.show(
                            context,
                            title: 'logout'.tr(),
                            message: 'sure_logout'.tr(),
                            confirmText: 'logout'.tr(),
                            confirmColor: Colors.red,
                          );
                          
                          if (confirmed) {
                            ref.read(adminAuthProvider.notifier).logout();
                            if (context.mounted) {
                              context.go('/admin/login');
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkGray,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryBlack.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      if (isMobile)
                        IconButton(
                          icon: const Icon(Icons.menu, color: AppTheme.primaryWhite),
                          onPressed: () {
                            // Open drawer on mobile
                          },
                        ),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryWhite,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ),
                      // Search Bar
                      if (searchController != null)
                        SizedBox(
                          width: 300,
                          child: TextField(
                            controller: searchController,
                            style: const TextStyle(color: AppTheme.primaryWhite),
                            decoration: InputDecoration(
                              hintText: 'search'.tr(),
                              hintStyle: const TextStyle(color: AppTheme.textGray),
                              prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGold),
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
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Content
                Expanded(
                  child: child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final bool isActive;

  const _NavItem({
    required this.icon,
    required this.title,
    required this.route,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primaryGold.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isActive
            ? Border.all(color: AppTheme.primaryGold, width: 1)
            : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? AppTheme.primaryGold : AppTheme.textGray,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? AppTheme.primaryGold : AppTheme.primaryWhite,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            fontFamily: AppTheme.fontFamily,
          ),
        ),
        onTap: () => context.go(route),
      ),
    );
  }
}
