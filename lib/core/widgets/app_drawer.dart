import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_theme.dart';
import '../providers/theme_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider);

    return Drawer(
      backgroundColor: AppTheme.primaryBlack,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.primaryGold,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: AppTheme.primaryGold,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CUPRA',
                          style: AppTheme.brandNameStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'men_only'.tr(),
                          style: const TextStyle(
                            color: AppTheme.textLightGray,
                            fontSize: 12,
                            fontFamily: AppTheme.fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
                  _DrawerItem(
                    icon: Icons.home_outlined,
                    title: 'home'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/home');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'products'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/products');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.new_releases_outlined,
                    title: 'new'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/new');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.local_offer_outlined,
                    title: 'sales'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/sale');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.category_outlined,
                    title: 'accessories'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/products?category=accessories');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.shopping_bag_outlined,
                    title: 'my_orders_menu'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/orders');
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.person_outline,
                    title: 'my_account_menu'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/profile');
                    },
                  ),
                  const Divider(color: AppTheme.mediumGray, height: 32),
                  _DrawerItem(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'admin_panel'.tr(),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/admin/login');
                    },
                  ),
                  const Divider(color: AppTheme.primaryGold, height: 32),
                  _DrawerItem(
                    icon: isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    title: isDarkMode ? 'dark_mode'.tr() : 'light_mode'.tr(),
                    trailing: Switch(
                      value: isDarkMode,
                      onChanged: (value) {
                        ref.read(themeModeProvider.notifier).setDarkMode(value);
                      },
                      activeColor: AppTheme.primaryGold,
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppTheme.primaryGold,
                    width: 1,
                  ),
                ),
              ),
              child: const Text(
                '© 2024 CUPRA',
                style: TextStyle(
                  color: AppTheme.textLightGray,
                  fontSize: 12,
                  fontFamily: AppTheme.fontFamily,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _DrawerItem({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryGold),
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.primaryWhite,
          fontSize: 16,
          fontFamily: AppTheme.fontFamily,
        ),
      ),
      trailing: trailing ?? const Icon(
        Icons.chevron_right,
        color: AppTheme.textLightGray,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }
}
