import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/admin_layout.dart';
import '../../../../core/providers/orders_provider.dart';
import '../../../../core/models/order.dart';
import '../../../../core/widgets/confirmation_dialog.dart';

class AdminOrdersScreen extends ConsumerStatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  ConsumerState<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends ConsumerState<AdminOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchType = 'order_id';
  bool _loaded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'preparing'.tr();
      case OrderStatus.processing:
        return 'processing'.tr();
      case OrderStatus.shipped:
        return 'shipped'.tr();
      case OrderStatus.delivered:
        return 'completed'.tr();
      case OrderStatus.cancelled:
        return 'cancelled'.tr();
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.blue;
      case OrderStatus.shipped:
        return Colors.purple;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(ordersProvider.notifier).loadOrders(null);
      });
    }
    final orders = ref.watch(ordersProvider);

    var filteredOrders = orders;

    if (_searchController.text.isNotEmpty) {
      filteredOrders = orders.where((order) {
        if (_searchType == 'order_id') {
          return order.id.contains(_searchController.text);
        } else {
          // Search by customer name (mock - in real app use customer name)
          return order.shippingAddress.toLowerCase().contains(_searchController.text.toLowerCase());
        }
      }).toList();
    }

    return AdminLayout(
      title: 'orders_management'.tr(),
      searchController: _searchController,
      child: Column(
        children: [
          // Search Type Selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                DropdownButton<String>(
                  value: _searchType,
                  dropdownColor: AppTheme.darkGray,
                  style: const TextStyle(color: AppTheme.primaryWhite),
                  items: [
                    DropdownMenuItem(
                      value: 'order_id',
                      child: Text('search_by_order_id'.tr()),
                    ),
                    DropdownMenuItem(
                      value: 'customer_name',
                      child: Text('search_by_customer'.tr()),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _searchType = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          // Orders List
          Expanded(
            child: filteredOrders.isEmpty
                ? Center(
                    child: Text(
                      'no_orders'.tr(),
                      style: const TextStyle(
                        color: AppTheme.textGray,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return Card(
                        color: AppTheme.darkGray,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          onTap: () => context.push('/admin/order/${order.id}'),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Order #${order.id.substring(order.id.length - 6)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryWhite,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(order.status).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _getStatusColor(order.status),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        _getStatusText(order.status),
                                        style: TextStyle(
                                          color: _getStatusColor(order.status),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          fontFamily: AppTheme.fontFamily,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  DateFormat('dd/MM/yyyy - HH:mm', 'he').format(order.date),
                                  style: const TextStyle(
                                    color: AppTheme.textGray,
                                    fontSize: 14,
                                    fontFamily: AppTheme.fontFamily,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${order.items.length} ${order.items.length == 1 ? 'item'.tr() : 'items'.tr()}',
                                  style: const TextStyle(
                                    color: AppTheme.textGray,
                                    fontSize: 14,
                                    fontFamily: AppTheme.fontFamily,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₪${order.totalAmount.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryGold,
                                        fontFamily: AppTheme.fontFamily,
                                      ),
                                    ),
                                    // Status Update Dropdown
                                    DropdownButton<OrderStatus>(
                                      value: order.status,
                                      dropdownColor: AppTheme.darkGray,
                                      style: const TextStyle(color: AppTheme.primaryWhite),
                                      items: OrderStatus.values.map((status) {
                                        return DropdownMenuItem(
                                          value: status,
                                          child: Text(_getStatusText(status)),
                                        );
                                      }).toList(),
                                      onChanged: (newStatus) async {
                                        if (newStatus != null && newStatus != order.status) {
                                          final confirmed = await ConfirmationDialog.show(
                                            context,
                                            title: 'confirm_change_status'.tr(),
                                            message: 'Are you sure you want to change the order status?',
                                          );
                                          
                                          if (confirmed == true) {
                                            ref.read(ordersProvider.notifier).updateOrderStatus(
                                                  order.id,
                                                  newStatus,
                                                );
                                          }
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
