import 'package:flutter/material.dart';
import '../../app/theme/app_theme.dart';

class ConfirmationDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.darkGray,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: AppTheme.primaryWhite,
            fontFamily: AppTheme.fontFamily,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: AppTheme.textGray,
            fontFamily: AppTheme.fontFamily,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              cancelText,
              style: const TextStyle(
                color: AppTheme.textGray,
                fontFamily: AppTheme.fontFamily,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor ?? AppTheme.primaryGold,
              foregroundColor: AppTheme.primaryBlack,
            ),
            child: Text(
              confirmText,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
              ),
            ),
          ),
        ],
      ),
    );

    return result ?? false;
  }
}
