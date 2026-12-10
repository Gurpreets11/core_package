import 'package:flutter/material.dart';

import '../../theme/app_theme_scope.dart';
import '../cards/app_card.dart';

/// Themed, quick, non-blocking feedback (a "Saved" toast, an error
/// message after a failed save) — the lightweight complement to
/// [AppDialogs], which is for things that need a response before the
/// user continues.
abstract final class AppSnackbar {
  /// Shows a success-toned snackbar.
  static void showSuccess(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration? duration,
  }) {
    _show(context, message,
        tone: AppStatusTone.success, action: action, duration: duration);
  }

  /// Shows an error-toned snackbar.
  static void showError(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration? duration,
  }) {
    _show(context, message,
        tone: AppStatusTone.danger, action: action, duration: duration);
  }

  /// Shows a warning-toned snackbar.
  static void showWarning(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration? duration,
  }) {
    _show(context, message,
        tone: AppStatusTone.warning, action: action, duration: duration);
  }

  /// Shows a neutral-toned snackbar.
  static void show(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration? duration,
  }) {
    _show(context, message,
        tone: AppStatusTone.neutral, action: action, duration: duration);
  }

  static void _show(
    BuildContext context,
    String message, {
    required AppStatusTone tone,
    SnackBarAction? action,
    Duration? duration,
  }) {
    final config = AppThemeScope.of(context);
    final (background, foreground) = switch (tone) {
      AppStatusTone.success => (config.success, config.onSuccess),
      AppStatusTone.warning => (config.warning, config.onWarning),
      AppStatusTone.danger => (config.error, config.onError),
      AppStatusTone.neutral => (config.surface, config.onSurface),
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: TextStyle(color: foreground)),
          backgroundColor: background,
          action: action,
          duration: duration ?? const Duration(seconds: 4),
          margin: EdgeInsets.all(config.spacing.md),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(config.borderRadius),
          ),
        ),
      );
  }
}
