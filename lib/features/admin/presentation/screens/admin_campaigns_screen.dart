import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/admin_layout.dart';

class AdminCampaignsScreen extends ConsumerWidget {
  const AdminCampaignsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdminLayout(
      title: 'discounts_campaigns'.tr(),
      child: Column(
        children: [
          // Create Campaign Button
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showCreateCampaignDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text('create_campaign'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGold,
                    foregroundColor: AppTheme.primaryBlack,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
              ],
            ),
          ),

          // Campaigns List (Mock)
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_offer_outlined,
                    size: 80,
                    color: AppTheme.textGray,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No active campaigns',
                    style: TextStyle(
                      color: AppTheme.textGray,
                      fontSize: 18,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateCampaignDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGray,
        title: Text(
          'create_campaign'.tr(),
          style: const TextStyle(color: AppTheme.primaryWhite),
        ),
        content: Text(
          'Campaign form will be implemented here with:\n- Campaign name\n- Start/end date\n- Discount percentage\n- Product selection',
          style: const TextStyle(color: AppTheme.textGray, fontFamily: AppTheme.fontFamily),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text('save'.tr()),
          ),
        ],
      ),
    );
  }
}
