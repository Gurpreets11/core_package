import 'package:flutter/material.dart';

import '../../theme/app_theme_scope.dart';
import '../buttons/app_button.dart';
import '../cards/app_card.dart';

/// A single option shown in an [AppActionSheet].
class AppActionSheetItem {
  /// Creates an [AppActionSheetItem].
  const AppActionSheetItem({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.isDestructive = false,
  });

  /// The option's display label.
  final String label;

  /// The value returned from [AppDialogs.showActionSheet] when tapped.
  final Object value;

  /// An optional leading icon.
  final IconData? icon;

  /// Overrides the icon color (e.g. green for WhatsApp). Ignored when
  /// [isDestructive] is `true`.
  final Color? iconColor;

  /// Renders the label in the theme's error color, for destructive
  /// actions (e.g. "Delete", "Log out").
  final bool isDestructive;
}

/// Themed dialog and bottom-sheet helpers, so every app confirms
/// destructive actions, shows alerts, and presents action sheets the
/// same way instead of each screen building its own `AlertDialog`.
abstract final class AppDialogs {
  /// Shows a confirm/cancel dialog. Returns `true` if the user
  /// confirmed, `false` if they cancelled or dismissed it.
  ///
  /// ```dart
  /// final confirmed = await AppDialogs.showConfirm(
  ///   context,
  ///   title: 'Delete lead?',
  ///   message: 'This can\'t be undone.',
  ///   isDestructive: true,
  /// );
  /// ```
  static Future<bool> showConfirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool isDestructive = false,
  }) async {
    final config = AppThemeScope.of(context);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: isDestructive ? config.error : config.primary,
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  /// Shows a result dialog: a tinted icon badge, a title, an optional
  /// message and one full-width button. Use it for outcomes such as
  /// "Ticket submitted" or "Payment failed".
  ///
  /// ```dart
  /// await AppDialogs.showStatus(
  ///   context,
  ///   tone: AppStatusTone.success,
  ///   title: 'Ticket Submitted!',
  ///   message: 'Our team will get back to you within 24 hours.',
  ///   buttonLabel: 'Done',
  /// );
  /// ```
  static Future<void> showStatus(
    BuildContext context, {
    required String title,
    String? message,
    AppStatusTone tone = AppStatusTone.success,
    IconData? icon,
    String buttonLabel = 'OK',
    bool barrierDismissible = true,
  }) {
    final config = AppThemeScope.of(context);
    final color = switch (tone) {
      AppStatusTone.success => config.success,
      AppStatusTone.warning => config.warning,
      AppStatusTone.danger => config.error,
      AppStatusTone.neutral => config.primary,
    };
    final resolvedIcon = icon ??
        switch (tone) {
          AppStatusTone.success => Icons.check_rounded,
          AppStatusTone.warning => Icons.warning_amber_rounded,
          AppStatusTone.danger => Icons.close_rounded,
          AppStatusTone.neutral => Icons.info_outline_rounded,
        };

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        final textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(resolvedIcon, color: color, size: 28),
              ),
              SizedBox(height: config.spacing.md),
              Text(
                title,
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                SizedBox(height: config.spacing.xs),
                Text(
                  message,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
          actions: [
            AppButton(
              label: buttonLabel,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
    );
  }

  /// Shows a single-button alert dialog (e.g. an error message).
  static Future<void> showAlert(
    BuildContext context, {
    required String title,
    required String message,
    String dismissLabel = 'OK',
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dismissLabel),
          ),
        ],
      ),
    );
  }

  /// Shows a bottom-sheet action list and returns the tapped item's
  /// [AppActionSheetItem.value], or `null` if dismissed.
  static Future<T?> showActionSheet<T extends Object>(
    BuildContext context, {
    String? title,
    required List<AppActionSheetItem> items,
  }) {
    final config = AppThemeScope.of(context);

    return showModalBottomSheet<T>(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(config.borderRadius),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Padding(
                padding: EdgeInsets.all(config.spacing.md),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            for (final item in items)
              ListTile(
                leading: item.icon != null
                    ? Icon(
                        item.icon,
                        color:
                            item.isDestructive ? config.error : item.iconColor,
                      )
                    : null,
                title: Text(
                  item.label,
                  style: TextStyle(
                    color: item.isDestructive ? config.error : null,
                  ),
                ),
                onTap: () => Navigator.of(sheetContext).pop(item.value as T),
              ),
          ],
        ),
      ),
    );
  }

  /// Shows a themed modal bottom sheet with a drag handle, keyboard-safe
  /// padding and an optional [title]. Returns the value popped from it.
  ///
  /// ```dart
  /// final note = await AppDialogs.showAppBottomSheet<String>(
  ///   context,
  ///   title: 'Add note',
  ///   builder: (ctx) => NoteForm(onSave: (n) => Navigator.pop(ctx, n)),
  /// );
  /// ```
  static Future<T?> showAppBottomSheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    bool isScrollControlled = true,
    bool isDismissible = true,
    bool showDragHandle = true,
  }) {
    final config = AppThemeScope.of(context);

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      showDragHandle: showDragHandle,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(config.borderRadius * 2),
        ),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: config.spacing.md,
          right: config.spacing.md,
          bottom:
              MediaQuery.viewInsetsOf(sheetContext).bottom + config.spacing.md,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) ...[
                Text(title,
                    style: Theme.of(sheetContext).textTheme.titleMedium),
                SizedBox(height: config.spacing.md),
              ],
              Builder(builder: builder),
            ],
          ),
        ),
      ),
    );
  }

  /// Shows a dialog containing a [Form] built by [builder]. The submit
  /// button validates the form first and then calls [onSubmit]; the
  /// dialog closes with its result if it is non-null.
  ///
  /// ```dart
  /// final name = await AppDialogs.showFormDialog<String>(
  ///   context,
  ///   title: 'Rename',
  ///   builder: (ctx) => AppTextField(label: 'Name', controller: c),
  ///   onSubmit: () async => c.text.trim(),
  /// );
  /// ```
  static Future<T?> showFormDialog<T>(
    BuildContext context, {
    required String title,
    required WidgetBuilder builder,
    required Future<T?> Function() onSubmit,
    String submitLabel = 'Save',
    String cancelLabel = 'Cancel',
  }) {
    return showDialog<T>(
      context: context,
      builder: (_) => _AppFormDialog<T>(
        title: title,
        builder: builder,
        onSubmit: onSubmit,
        submitLabel: submitLabel,
        cancelLabel: cancelLabel,
      ),
    );
  }
}

class _AppFormDialog<T> extends StatefulWidget {
  const _AppFormDialog({
    required this.title,
    required this.builder,
    required this.onSubmit,
    required this.submitLabel,
    required this.cancelLabel,
  });

  final String title;
  final WidgetBuilder builder;
  final Future<T?> Function() onSubmit;
  final String submitLabel;
  final String cancelLabel;

  @override
  State<_AppFormDialog<T>> createState() => _AppFormDialogState<T>();
}

class _AppFormDialogState<T> extends State<_AppFormDialog<T>> {
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final result = await widget.onSubmit();
      if (mounted && result != null) Navigator.of(context).pop(result);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(child: Builder(builder: widget.builder)),
      ),
      actions: [
        AppButton(
          label: widget.cancelLabel,
          variant: AppButtonVariant.text,
          expand: false,
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
        ),
        AppButton(
          label: widget.submitLabel,
          expand: false,
          isLoading: _submitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}

/// A convenience wrapper for showing an [AppButton]-driven confirm
/// bottom sheet when you need more than the two-button [AppDialogs]
/// confirm dialog (e.g. a longer message plus a full-width CTA).
class AppConfirmSheet extends StatelessWidget {
  /// Creates an [AppConfirmSheet].
  const AppConfirmSheet({
    required this.title,
    required this.message,
    required this.onConfirm,
    this.confirmLabel = 'Confirm',
    this.isDestructive = false,
    super.key,
  });

  /// The sheet's title.
  final String title;

  /// The sheet's body message.
  final String message;

  /// Called when the confirm button is tapped, before the sheet closes.
  final VoidCallback onConfirm;

  /// The confirm button's label.
  final String confirmLabel;

  /// Renders the confirm button in the theme's error color.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(config.spacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: config.spacing.xs),
            Text(message),
            SizedBox(height: config.spacing.md),
            AppButton(
              label: confirmLabel,
              variant: isDestructive
                  ? AppButtonVariant.secondary
                  : AppButtonVariant.primary,
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
            ),
          ],
        ),
      ),
    );
  }
}
