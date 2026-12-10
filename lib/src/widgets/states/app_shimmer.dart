import 'package:flutter/material.dart';

import '../../theme/app_theme_scope.dart';

/// A themed shimmer/skeleton loading placeholder — a self-contained
/// gradient animation with no extra package dependency, so it stays
/// lightweight for a package meant to be widely reused.
///
/// Wrap a placeholder shape (usually a colored [Container]) in
/// [AppShimmer] to animate it:
///
/// ```dart
/// AppShimmer(
///   child: Container(
///     height: 16,
///     decoration: BoxDecoration(
///       color: Colors.white, // any solid color — the shimmer masks it
///       borderRadius: BorderRadius.circular(4),
///     ),
///   ),
/// )
/// ```
///
/// For a full list-row skeleton, see [AppShimmerListTile].
class AppShimmer extends StatefulWidget {
  /// Creates an [AppShimmer] wrapping [child].
  const AppShimmer({
    required this.child,
    this.duration = const Duration(milliseconds: 1200),
    super.key,
  });

  /// The placeholder shape to animate a shimmer sweep across.
  final Widget child;

  /// How long one shimmer sweep takes.
  final Duration duration;

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);
    final base = config.onSurface.withValues(alpha: 0.08);
    final highlight = config.onSurface.withValues(alpha: 0.16);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            final slide = _controller.value;
            return LinearGradient(
              colors: [base, highlight, base],
              stops: const [0.35, 0.5, 0.65],
              begin: Alignment(-1 - slide * 2, 0),
              end: Alignment(1 - slide * 2, 0),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// A ready-made shimmering placeholder shaped like a typical list row
/// (leading circle avatar + two lines of text), for list screens
/// showing a loading state before real data arrives.
class AppShimmerListTile extends StatelessWidget {
  /// Creates an [AppShimmerListTile].
  const AppShimmerListTile({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: config.spacing.md,
        vertical: config.spacing.sm,
      ),
      child: AppShimmer(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: config.spacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(height: config.spacing.xs),
                  Container(
                    height: 12,
                    width: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single shimmering placeholder block — the building piece for
/// custom skeleton layouts.
///
/// ```dart
/// const AppSkeletonBox(height: 120) // a card-sized skeleton
/// const AppSkeletonBox(width: 40, height: 40, circle: true)
/// ```
class AppSkeletonBox extends StatelessWidget {
  /// Creates an [AppSkeletonBox].
  const AppSkeletonBox({
    this.width = double.infinity,
    this.height = 16,
    this.circle = false,
    this.borderRadius,
    super.key,
  });

  /// Box width. Defaults to filling the available width.
  final double width;

  /// Box height.
  final double height;

  /// Whether to render as a circle (uses [height] as the diameter).
  final bool circle;

  /// Corner radius; defaults to the theme's shared radius.
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);

    return AppShimmer(
      child: Container(
        width: circle ? height : width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle
              ? null
              : BorderRadius.circular(borderRadius ?? config.borderRadius),
        ),
      ),
    );
  }
}

/// A non-scrollable column of skeleton rows for a list's loading state.
/// Defaults to [AppShimmerListTile]; pass [itemBuilder] for a custom
/// row shape (e.g. `(_, __) => const AppSkeletonBox(height: 96)`).
class AppSkeletonList extends StatelessWidget {
  /// Creates an [AppSkeletonList].
  const AppSkeletonList({
    this.itemCount = 6,
    this.itemBuilder,
    this.spacing,
    this.padding,
    super.key,
  });

  /// Number of placeholder rows.
  final int itemCount;

  /// Builds a custom placeholder row.
  final IndexedWidgetBuilder? itemBuilder;

  /// Gap between rows when [itemBuilder] is used.
  final double? spacing;

  /// Outer padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final config = AppThemeScope.of(context);
    final builder = itemBuilder;

    return ListView.separated(
      padding: padding ??
          (builder != null ? EdgeInsets.all(config.spacing.md) : null),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      separatorBuilder: (_, __) =>
          SizedBox(height: builder != null ? spacing ?? config.spacing.sm : 0),
      itemBuilder: builder ?? (_, __) => const AppShimmerListTile(),
    );
  }
}
