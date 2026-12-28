import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../services/app_state.dart';

/// Short message at the bottom of the screen.
void showMessage(BuildContext context, String message, {bool error = false}) {
  final white = AppText.body.copyWith(color: AppColors.white);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message, style: white),
      backgroundColor: error ? AppColors.missedText : AppColors.navy,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
    ));
}

/// Asks before something is deleted. Returns true only when confirmed.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  String action = 'Delete',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      title: Text(title, style: AppText.cardTitle),
      content: Text(message, style: AppText.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.missedText),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Runs a database action for a screen: tracks the loading state, stops double
/// taps, and shows any error as a message.
mixin ActionRunner<T extends StatefulWidget> on State<T> {
  bool busy = false;

  /// Returns true when [action] finished without an error and the screen is
  /// still open.
  Future<bool> run(Future<void> Function() action, {String? success}) async {
    if (busy) return false;
    setState(() => busy = true);
    String? error;
    try {
      await action();
    } on AppException catch (e) {
      error = e.message;
    } catch (e, stack) {
      debugPrint('$e\n$stack');
      error = 'Something went wrong. Please try again.';
    }
    if (!mounted) return false;
    setState(() => busy = false);
    if (error != null) {
      showMessage(context, error, error: true);
      return false;
    }
    if (success != null) showMessage(context, success);
    return true;
  }
}

/// Three-dot menu with Edit and Delete.
class EditDeleteMenu extends StatelessWidget {
  const EditDeleteMenu({
    super.key,
    required this.label,
    required this.onEdit,
    required this.onDelete,
  });

  final String label;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Options for $label',
      color: AppColors.white,
      icon: const Icon(Icons.more_vert, size: 22, color: AppColors.navy),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.buttonRadius),
      ),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
            value: onEdit, child: Text('Edit', style: AppText.button)),
        PopupMenuItem(
          value: onDelete,
          child: Text('Delete',
              style: AppText.button.copyWith(color: AppColors.missedText)),
        ),
      ],
    );
  }
}
