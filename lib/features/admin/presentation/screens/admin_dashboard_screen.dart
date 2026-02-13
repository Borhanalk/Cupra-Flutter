import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/providers/data_providers.dart';
import '../../../../core/providers/orders_provider.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(ordersProvider.notifier).loadOrders(null);
      });
    }
    final products = ref.watch(productsProvider);
    final orders = ref.watch(ordersProvider);

    return AdminLayout(
      title: 'admin_dashboard'.tr(),
      child: products.when(
        data: (productsList) {
          int productsCount = productsList.length;
          int ordersCount = orders.length;
          double revenue = 0.0;
          int customersCount = 0;

          // Calculate revenue from orders
          for (var order in orders) {
            revenue += order.totalAmount;
          }

          // Mock customers count (in real app, get from users provider)
          customersCount = 150;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats Cards
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: MediaQuery.of(context).size.width < 600 ? 2 : 4,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.5,
                  children: [
                    _StatCard(
                      title: 'products_count'.tr(),
                      value: productsCount.toString(),
                      icon: Icons.inventory_2_outlined,
                      color: AppTheme.primaryGold,
                    ),
                    _StatCard(
                      title: 'orders_count'.tr(),
                      value: ordersCount.toString(),
                      icon: Icons.shopping_bag_outlined,
                      color: Colors.blue,
                    ),
                    _StatCard(
                      title: 'revenue'.tr(),
                      value: '₪${revenue.toStringAsFixed(0)}',
                      icon: Icons.attach_money_outlined,
                      color: Colors.green,
                    ),
                    _StatCard(
                      title: 'customers'.tr(),
                      value: customersCount.toString(),
                      icon: Icons.people_outlined,
                      color: Colors.purple,
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Recent Orders
                const Text(
                  'Recent orders',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryWhite,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: AppTheme.darkGray,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: orders.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              'no_orders'.tr(),
                              style: const TextStyle(
                                color: AppTheme.textGray,
                                fontFamily: AppTheme.fontFamily,
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: orders.length > 5 ? 5 : orders.length,
                          itemBuilder: (context, index) {
                            final order = orders[index];
                            return ListTile(
                              title: Text(
                                'Order #${order.id.substring(order.id.length - 6)}',
                                style: const TextStyle(
                                  color: AppTheme.primaryWhite,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                              subtitle: Text(
                                '₪${order.totalAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: AppTheme.textGray,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                              trailing: Text(
                                order.status.toString().split('.').last,
                                style: const TextStyle(
                                  color: AppTheme.primaryGold,
                                  fontFamily: AppTheme.fontFamily,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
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
                'Error loading data',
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
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.darkGray,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 32),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textGray,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
