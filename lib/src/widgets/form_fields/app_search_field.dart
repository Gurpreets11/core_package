import 'package:flutter/material.dart';

import '../../theme/app_theme_scope.dart';
import '../../utils/debouncer.dart';

/// A themed search field with a debounced [onChanged] callback and a
/// clear button that appears once text is entered.
///
/// Pass your own [controller]/[focusNode] to clear, prefill or focus it
/// from outside (e.g. a search toggle in an app bar).
///
/// ```dart
/// AppSearchField(
///   hintText: 'Search leads',
///   autofocus: true,
///   onChanged: (query) => ref.read(leadsControllerProvider.notifier)
///       .search(query),
/// )
/// ```
class AppSearchField extends StatefulWidget {
  /// Creates an [AppSearchField].
  const AppSearchField({
    required this.onChanged,
    this.hintText = 'Search',
    this.debounceDuration = const Duration(milliseconds: 400),
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.onSubmitted,
    this.onCleared,
    this.showClearButton = true,
    this.enabled = true,
    super.key,
  });

  /// Called with the current text after [debounceDuration] has passed
  /// since the last keystroke.
  final ValueChanged<String> onChanged;

  /// Placeholder text shown when empty.
  final String hintText;

  /// How long to wait after typing stops before calling [onChanged].
  final Duration debounceDuration;

  /// Optional external controller. If omitted, one is created and
  /// disposed internally.
  final TextEditingController? controller;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether the field requests focus when first built.
  final bool autofocus;

  /// Called immediately (not debounced) on keyboard submit.
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button is tapped.
  final VoidCallback? onCleared;

  /// Whether to show the clear button once text is entered.
  final bool showClearButton;

  /// Whether the field accepts input.
  final bool enabled;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _ownedController;
  late Debouncer _debouncer;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _debouncer = Debouncer(delay: widget.debounceDuration);
  }

  @override
  void didUpdateWidget(AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.debounceDuration != widget.debounceDuration) {
      _debouncer.dispose();
      _debouncer = Debouncer(delay: widget.debounceDuration);
    }
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    widget.onChanged('');
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);

    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      textInputAction: TextInputAction.search,
      onChanged: (value) => _debouncer.run(() => widget.onChanged(value)),
      onSubmitted: widget.onSubmitted == null
          ? null
          : (value) {
              _debouncer.cancel();
              widget.onSubmitted!(value);
            },
      decoration: InputDecoration(
        hintText: widget.hintText,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: !widget.showClearButton
            ? null
            : ValueListenableBuilder<TextEditingValue>(
                valueListenable: _controller,
                builder: (context, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear',
                    onPressed: _clear,
                  );
                },
              ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(config.resolvedFieldBorderRadius),
        ),
      ),
    );
  }
}
