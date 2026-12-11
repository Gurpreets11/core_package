import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';

import 'gallery_page.dart';

void main() => runApp(const GalleryApp());

/// Demo brand: indigo/violet with a gradient, rounded header.
final _config = AppThemeConfig.fallback().copyWith(
  primary: const Color(0xFF4F46E5),
  secondary: const Color(0xFF7C3AED),
  borderRadius: 14,
  appBarGradient: const LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  ),
  cardStyle: const AppCardStyle(borderRadius: 20),
);

ThemeData _theme(Brightness brightness) {
  final base = _config.toThemeData(brightness: brightness);
  return base.copyWith(
    appBarTheme: base.appBarTheme.copyWith(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
    ),
  );
}

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggle() => setState(
        () =>
            _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
      );

  @override
  Widget build(BuildContext context) {
    return AppThemeScope(
      config: _config,
      child: MaterialApp(
        title: 'core_package gallery',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: _mode,
        home: GalleryPage(
          isDark: _mode == ThemeMode.dark,
          onToggleTheme: _toggle,
        ),
      ),
    );
  }
}
