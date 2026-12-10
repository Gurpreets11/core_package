import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme_scope.dart';
import '../../validators/validators.dart';

/// A themed text field, wrapping [TextFormField] so every app gets
/// consistent border radius, spacing, and error styling from
/// [AppThemeScope] without repeating decoration code per screen.
///
/// ```dart
/// AppTextField(
///   label: 'Email',
///   controller: emailController,
///   validator: Validators.compose([
///     Validators.required(),
///     Validators.email(),
///   ]),
/// )
///
/// // Multi-line notes field:
/// AppTextField(
///   label: 'Notes',
///   hintText: 'Add a note…',
///   minLines: 3,
///   maxLines: 6,
///   maxLength: 500,
/// )
/// ```
class AppTextField extends StatelessWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    required this.label,
    this.controller,
    this.initialValue,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.helperText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.autofocus = false,
    this.inputFormatters,
    this.autofillHints,
    this.autovalidateMode,
    super.key,
  });

  /// The floating label text.
  final String label;

  /// Controls the field's text. Optional if you're managing state
  /// another way (e.g. via `onChanged` alone).
  final TextEditingController? controller;

  /// The starting text when no [controller] is supplied.
  final String? initialValue;

  /// A [Validator] run by the surrounding `Form` on submit.
  final Validator? validator;

  /// Whether to obscure input (for password fields). Forces a single
  /// line regardless of [maxLines].
  final bool obscureText;

  /// The keyboard type. Defaults to multiline when [maxLines] != 1.
  final TextInputType? keyboardType;

  /// Optional helper text shown below the field.
  final String? helperText;

  /// Placeholder text shown inside the field while it is empty.
  final String? hintText;

  /// An optional leading icon.
  final IconData? prefixIcon;

  /// An optional trailing widget (e.g. a show/hide-password toggle).
  final Widget? suffixIcon;

  /// Whether the field accepts input.
  final bool enabled;

  /// Whether the text can be selected but not edited (e.g. a field that
  /// opens a picker via [onTap]).
  final bool readOnly;

  /// Called on every keystroke.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the field is tapped.
  final VoidCallback? onTap;

  /// Maximum visible lines. Pass `null` for an unbounded, growing field.
  final int? maxLines;

  /// Minimum visible lines.
  final int? minLines;

  /// Maximum character count; shows a counter when set.
  final int? maxLength;

  /// The keyboard action button (next, done, search…).
  final TextInputAction? textInputAction;

  /// How the keyboard capitalizes input.
  final TextCapitalization textCapitalization;

  /// Controls focus for this field.
  final FocusNode? focusNode;

  /// Whether the field requests focus when first built.
  final bool autofocus;

  /// Input restrictions/formatting (e.g. digits only).
  final List<TextInputFormatter>? inputFormatters;

  /// Autofill hints passed to the platform.
  final Iterable<String>? autofillHints;

  /// When the field validates itself.
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);
    final fieldStyle = config.fieldStyle;
    final effectiveMaxLines = obscureText ? 1 : maxLines;
    final isMultiline = effectiveMaxLines == null || effectiveMaxLines > 1;

    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      validator: validator,
      obscureText: obscureText,
      keyboardType:
          keyboardType ?? (isMultiline ? TextInputType.multiline : null),
      enabled: enabled,
      readOnly: readOnly,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      maxLines: effectiveMaxLines,
      minLines: obscureText ? null : minLines,
      maxLength: maxLength,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      focusNode: focusNode,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      autofillHints: autofillHints,
      autovalidateMode: autovalidateMode,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
        alignLabelWithHint: isMultiline,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon,
        filled: fieldStyle.filled,
        fillColor: fieldStyle.filled
            ? fieldStyle.fillColor ?? config.onSurface.withValues(alpha: 0.04)
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            config.resolvedFieldBorderRadius,
          ),
        ),
      ),
    );
  }
}
