import 'package:flutter/material.dart';

import '../../theme/app_theme_scope.dart';

/// A single item in an [AppCommonBar]'s overflow (3-dot) menu.
class AppOverflowMenuItem {
  /// Creates an [AppOverflowMenuItem].
  const AppOverflowMenuItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.isDestructive = false,
  });

  /// The item's label.
  final String label;

  /// Called when the item is selected.
  final VoidCallback onTap;

  /// An optional leading icon.
  final IconData? icon;

  /// Renders the label/icon in the theme's error color (e.g. "Delete
  /// account", "Log out").
  final bool isDestructive;
}

/// A themed [AppBar] wrapper — mainly exists so every screen constructs
/// its app bar the same way (and so future shared behavior, like a
/// consistent back-button icon, a global search action, or an overflow
/// menu, has one place to live) rather than each screen configuring
/// `AppBar` from scratch.
///
/// Colors come from `ThemeData.appBarTheme`, which the app's theme
/// config already sets — this widget doesn't read the theme scope
/// directly so it always matches whatever `Theme.of(context)` currently
/// is (light or dark).
///
/// ```dart
/// Scaffold(
///   appBar: AppCommonBar(
///     title: 'Leads',
///     actions: [
///       IconButton(icon: Icon(Icons.search), onPressed: () {}),
///     ],
///     overflowMenuItems: [
///       AppOverflowMenuItem(
///         label: 'Settings',
///         icon: Icons.settings_outlined,
///         onTap: () => context.push('/settings'),
///       ),
///       AppOverflowMenuItem(
///         label: 'Log out',
///         icon: Icons.logout,
///         isDestructive: true,
///         onTap: () => authController.logout(),
///       ),
///     ],
///   ),
///   drawer: const AppNavigationDrawer(...),
///   body: ...,
/// )
/// ```
class AppCommonBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates an [AppCommonBar].
  const AppCommonBar({
    required this.title,
    this.actions,
    this.showBackButton = true,
    this.bottom,
    this.overflowMenuItems,
    this.titleWidget,
    this.leading,
    this.centerTitle,
    this.gradient,
    this.flexibleSpace,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.shape,
    super.key,
  });

  /// The title text shown in the app bar.
  final String title;

  /// Trailing action widgets (icons/buttons), shown before the
  /// overflow menu (if any).
  final List<Widget>? actions;

  /// Whether to show the automatic back/close button when there's a
  /// route to pop. Set to `false` on root screens (e.g. the home tab).
  final bool showBackButton;

  /// An optional bottom widget (e.g. a `TabBar`).
  final PreferredSizeWidget? bottom;

  /// If provided and non-empty, shows a 3-dot overflow menu as the
  /// last action, with these items in order.
  final List<AppOverflowMenuItem>? overflowMenuItems;

  /// A custom title widget; overrides [title] when set.
  final Widget? titleWidget;

  /// A custom leading widget (replaces the default back/drawer button).
  final Widget? leading;

  /// Whether to center the title. `null` uses the platform default.
  final bool? centerTitle;

  /// A background gradient. Makes the bar background transparent and
  /// paints the gradient behind it. Ignored if [flexibleSpace] is set.
  final Gradient? gradient;

  /// A custom widget stacked behind the toolbar (image, pattern…).
  final Widget? flexibleSpace;

  /// Overrides the theme's app bar background color.
  final Color? backgroundColor;

  /// Overrides the theme's app bar foreground (title/icon) color.
  final Color? foregroundColor;

  /// Overrides the app bar elevation.
  final double? elevation;

  /// The bar's shape (e.g. rounded bottom corners). Falls back to
  /// `AppBarTheme.shape`. The gradient is clipped to it.
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) {
    final items = overflowMenuItems;
    final effectiveGradient =
        gradient ?? AppThemeScope.of(context).appBarGradient;
    final effectiveShape = shape ?? AppBarTheme.of(context).shape;

    return AppBar(
      shape: effectiveShape,
      clipBehavior: effectiveShape != null ? Clip.antiAlias : null,
      title: titleWidget ?? Text(title),
      leading: leading,
      centerTitle: centerTitle,
      elevation: elevation,
      foregroundColor: foregroundColor,
      backgroundColor: effectiveGradient != null && flexibleSpace == null
          ? Colors.transparent
          : backgroundColor,
      flexibleSpace: flexibleSpace ??
          (effectiveGradient != null
              ? DecoratedBox(
                  decoration: BoxDecoration(gradient: effectiveGradient),
                )
              : null),
      actions: [
        ...?actions,
        if (items != null && items.isNotEmpty) _OverflowMenuButton(items),
      ],
      automaticallyImplyLeading: showBackButton,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        kToolbarHeight + (bottom?.preferredSize.height ?? 0),
      );
}

/// A themed [SliverAppBar] for collapsing headers, with the same
/// [gradient] / overflow-menu support as [AppCommonBar].
///
/// ```dart
/// CustomScrollView(slivers: [
///   AppSliverBar(
///     title: 'Lead details',
///     expandedHeight: 180,
///     gradient: LinearGradient(colors: [primary, secondary]),
///     background: LeadHeader(lead),
///   ),
///   ...
/// ])
/// ```
class AppSliverBar extends StatelessWidget {
  /// Creates an [AppSliverBar].
  const AppSliverBar({
    required this.title,
    this.titleWidget,
    this.actions,
    this.overflowMenuItems,
    this.leading,
    this.showBackButton = true,
    this.expandedHeight,
    this.background,
    this.gradient,
    this.pinned = true,
    this.floating = false,
    this.snap = false,
    this.stretch = false,
    this.shape,
    this.centerTitle,
    this.backgroundColor,
    this.foregroundColor,
    this.bottom,
    super.key,
  });

  /// The bar title text.
  final String title;

  /// A custom title widget; overrides [title] when set.
  final Widget? titleWidget;

  /// Trailing action widgets.
  final List<Widget>? actions;

  /// Items for an overflow (3-dot) menu.
  final List<AppOverflowMenuItem>? overflowMenuItems;

  /// A custom leading widget.
  final Widget? leading;

  /// Whether to show the automatic back button.
  final bool showBackButton;

  /// Height when fully expanded.
  final double? expandedHeight;

  /// Content shown in the expanded area, above [gradient].
  final Widget? background;

  /// A background gradient painted behind [background].
  final Gradient? gradient;

  /// Whether the collapsed bar stays visible.
  final bool pinned;

  /// Whether the bar reappears as soon as the user scrolls up.
  final bool floating;

  /// Whether a floating bar snaps fully into view.
  final bool snap;

  /// Whether the bar stretches on overscroll.
  final bool stretch;

  /// The bar's shape. Falls back to `AppBarTheme.shape`.
  final ShapeBorder? shape;

  /// Whether to center the title.
  final bool? centerTitle;

  /// Overrides the background color (ignored when [gradient] is set).
  final Color? backgroundColor;

  /// Overrides the foreground color.
  final Color? foregroundColor;

  /// An optional bottom widget (e.g. a TabBar).
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context) {
    final items = overflowMenuItems;
    final effectiveGradient =
        gradient ?? AppThemeScope.of(context).appBarGradient;
    final effectiveShape = shape ?? AppBarTheme.of(context).shape;
    final hasFlexible = effectiveGradient != null || background != null;

    return SliverAppBar(
      snap: snap,
      stretch: stretch,
      shape: effectiveShape,
      clipBehavior: effectiveShape != null ? Clip.antiAlias : null,
      title: titleWidget ?? Text(title),
      leading: leading,
      automaticallyImplyLeading: showBackButton,
      centerTitle: centerTitle,
      pinned: pinned,
      floating: floating,
      expandedHeight: expandedHeight,
      foregroundColor: foregroundColor,
      backgroundColor:
          effectiveGradient != null ? Colors.transparent : backgroundColor,
      bottom: bottom,
      actions: [
        ...?actions,
        if (items != null && items.isNotEmpty) _OverflowMenuButton(items),
      ],
      flexibleSpace: hasFlexible
          ? Stack(
              fit: StackFit.expand,
              children: [
                if (effectiveGradient != null)
                  DecoratedBox(
                    decoration: BoxDecoration(gradient: effectiveGradient),
                  ),
                if (background != null)
                  FlexibleSpaceBar(background: background),
              ],
            )
          : null,
    );
  }
}

class _OverflowMenuButton extends StatelessWidget {
  const _OverflowMenuButton(this.items);

  final List<AppOverflowMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return PopupMenuButton<int>(
      icon: const Icon(Icons.more_vert),
      onSelected: (index) => items[index].onTap(),
      itemBuilder: (context) => [
        for (var i = 0; i < items.length; i++)
          PopupMenuItem<int>(
            value: i,
            child: Row(
              children: [
                if (items[i].icon != null) ...[
                  Icon(
                    items[i].icon,
                    color: items[i].isDestructive ? errorColor : null,
                  ),
                  const SizedBox(width: 12),
                ],
                Text(
                  items[i].label,
                  style: TextStyle(
                    color: items[i].isDestructive ? errorColor : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
