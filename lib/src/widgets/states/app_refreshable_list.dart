import 'package:flutter/material.dart';

import 'app_shimmer.dart';
import 'app_state_placeholders.dart';

/// A pull-to-refresh list that handles the loading, empty and error
/// states, so screens don't repeat the `RefreshIndicator` +
/// scrollable-empty-state pattern.
///
/// The empty and error states stay scrollable, so pull-to-refresh
/// still works when there are no items.
///
/// ```dart
/// AppRefreshableList<Lead>(
///   items: leads,
///   isLoading: state.isLoading && leads.isEmpty,
///   onRefresh: () => ref.refresh(leadsProvider.future),
///   emptyTitle: 'No leads yet',
///   itemBuilder: (context, lead, index) => LeadTile(lead),
/// )
/// ```
///
/// For infinite scroll, use [AppPaginatedListView] instead.
class AppRefreshableList<T> extends StatelessWidget {
  /// Creates an [AppRefreshableList].
  const AppRefreshableList({
    required this.items,
    required this.itemBuilder,
    required this.onRefresh,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyWidget,
    this.loadingWidget,
    this.separatorBuilder,
    this.padding,
    this.controller,
    this.header,
    super.key,
  });

  /// The items to render.
  final List<T> items;

  /// Builds one row.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Called on pull-to-refresh.
  final Future<void> Function() onRefresh;

  /// Shows [loadingWidget] (skeleton rows by default) instead of the list.
  final bool isLoading;

  /// If set (and [items] is empty), shows an [AppErrorState].
  final String? errorMessage;

  /// Retry action for the error state. Defaults to [onRefresh].
  final VoidCallback? onRetry;

  /// Empty-state title.
  final String emptyTitle;

  /// Empty-state supporting text.
  final String? emptyMessage;

  /// Empty-state icon.
  final IconData emptyIcon;

  /// A fully custom empty state; overrides the title/message/icon.
  final Widget? emptyWidget;

  /// A custom loading widget. Defaults to [AppSkeletonList].
  final Widget? loadingWidget;

  /// Optional separator between rows.
  final IndexedWidgetBuilder? separatorBuilder;

  /// List padding.
  final EdgeInsetsGeometry? padding;

  /// Optional scroll controller.
  final ScrollController? controller;

  /// An optional widget shown above the items (scrolls with them).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return loadingWidget ?? const AppSkeletonList();

    final Widget content;
    if (items.isEmpty) {
      final placeholder = errorMessage != null
          ? AppErrorState(
              message: errorMessage!,
              onRetry: onRetry ?? () => onRefresh(),
            )
          : emptyWidget ??
              AppEmptyState(
                title: emptyTitle,
                message: emptyMessage,
                icon: emptyIcon,
              );
      content = LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  if (header != null) header!,
                  Expanded(child: placeholder),
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      final offset = header != null ? 1 : 0;
      Widget row(BuildContext context, int i) => header != null && i == 0
          ? header!
          : itemBuilder(context, items[i - offset], i - offset);
      final count = items.length + offset;
      content = separatorBuilder != null
          ? ListView.separated(
              controller: controller,
              padding: padding,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: count,
              itemBuilder: row,
              separatorBuilder: separatorBuilder!,
            )
          : ListView.builder(
              controller: controller,
              padding: padding,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: count,
              itemBuilder: row,
            );
    }

    return RefreshIndicator(onRefresh: onRefresh, child: content);
  }
}
