import 'package:flutter/material.dart';

/// Shows a Material 3 confirmation dialog before destructive per-tab reset actions.
Future<bool> showConfirmResetDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Clear',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
