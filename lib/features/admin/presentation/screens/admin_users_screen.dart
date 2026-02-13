import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/admin_layout.dart';

// Mock users provider
final mockUsersProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return [
    {
      'id': '1',
      'name': 'John Doe',
      'email': 'yohanan@example.com',
      'status': 'active',
    },
    {
      'id': '2',
      'name': 'David Smith',
      'email': 'david@example.com',
      'status': 'active',
    },
    {
      'id': '3',
      'name': 'Abraham Wilson',
      'email': 'avraham@example.com',
      'status': 'blocked',
    },
  ];
});

class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(mockUsersProvider);

    return AdminLayout(
      title: 'users_management'.tr(),
      child: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          final isBlocked = user['status'] == 'blocked';

          return Card(
            color: AppTheme.darkGray,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryGold,
                child: Text(
                  user['name'].toString().substring(0, 1),
                  style: const TextStyle(
                    color: AppTheme.primaryBlack,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                user['name'],
                style: const TextStyle(
                  color: AppTheme.primaryWhite,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              subtitle: Text(
                user['email'],
                style: const TextStyle(
                  color: AppTheme.textGray,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isBlocked
                          ? Colors.red.withOpacity(0.2)
                          : Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isBlocked ? Colors.red : Colors.green,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      isBlocked ? 'blocked'.tr() : 'active'.tr(),
                      style: TextStyle(
                        color: isBlocked ? Colors.red : Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      isBlocked ? Icons.lock_open : Icons.lock,
                      color: isBlocked ? Colors.green : Colors.red,
                    ),
                    onPressed: () {
                      // TODO: Toggle block/unblock
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isBlocked ? 'unblock_user'.tr() : 'block_user'.tr(),
                          ),
                          backgroundColor: AppTheme.primaryGold,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
