import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _gradient = LinearGradient(colors: [Colors.indigo, Colors.purple]);

Finder _gradientBox(Gradient g) => find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).gradient == g,
    );

Widget _app(Widget child, {AppThemeConfig? config}) => AppThemeScope(
      config: config ?? AppThemeConfig.fallback(),
      child: MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  group('AppCommonBar', () {
    testWidgets('shows the title', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(appBar: AppCommonBar(title: 'Leads')),
        ),
      );

      expect(find.text('Leads'), findsOneWidget);
    });

    testWidgets('does not show an overflow menu when items is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(appBar: AppCommonBar(title: 'Leads')),
        ),
      );

      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('shows an overflow menu with the given items', (
      tester,
    ) async {
      var settingsTapped = false;
      var logoutTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppCommonBar(
              title: 'Leads',
              overflowMenuItems: [
                AppOverflowMenuItem(
                  label: 'Settings',
                  icon: Icons.settings_outlined,
                  onTap: () => settingsTapped = true,
                ),
                AppOverflowMenuItem(
                  label: 'Log out',
                  icon: Icons.logout,
                  isDestructive: true,
                  onTap: () => logoutTapped = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.more_vert), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(settingsTapped, isTrue);
      expect(logoutTapped, isFalse);
    });
  });

  group('App bar gradient and shape', () {
    testWidgets('AppCommonBar paints a gradient and clips to its shape',
        (tester) async {
      const shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      );
      await tester.pumpWidget(AppThemeScope(
        config: AppThemeConfig.fallback(),
        child: const MaterialApp(
          home: Scaffold(
            appBar:
                AppCommonBar(title: 'Leads', gradient: _gradient, shape: shape),
          ),
        ),
      ));

      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, Colors.transparent);
      expect(bar.shape, shape);
      expect(bar.clipBehavior, Clip.antiAlias);
      expect(_gradientBox(_gradient), findsOneWidget);
    });

    testWidgets('AppCommonBar uses the theme gradient by default',
        (tester) async {
      await tester.pumpWidget(AppThemeScope(
        config: AppThemeConfig.fallback().copyWith(appBarGradient: _gradient),
        child: const MaterialApp(
          home: Scaffold(appBar: AppCommonBar(title: 'Leads')),
        ),
      ));

      expect(_gradientBox(_gradient), findsOneWidget);
    });

    testWidgets('AppSliverBar paints a gradient', (tester) async {
      await tester.pumpWidget(_app(const CustomScrollView(
        slivers: [
          AppSliverBar(title: 'Reports', gradient: _gradient),
          SliverToBoxAdapter(child: SizedBox(height: 1000)),
        ],
      )));

      final bar = tester.widget<SliverAppBar>(find.byType(SliverAppBar));
      expect(bar.backgroundColor, Colors.transparent);
      expect(_gradientBox(_gradient), findsOneWidget);
    });
  });
}
