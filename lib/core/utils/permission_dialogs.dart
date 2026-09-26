import 'package:flutter/material.dart';

/// Shows an explanatory dialog before sending the user to system settings
/// (or the OS permission prompt). Returns `true` if the user chose to continue.
Future<bool> showPermissionRationaleDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Open settings',
  String cancelLabel = 'Not now',
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
