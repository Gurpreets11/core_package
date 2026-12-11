import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {AppThemeConfig? config}) => AppThemeScope(
      config: config ?? AppThemeConfig.fallback(),
      child: MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  group('AppRefreshableList', () {
    Widget list({
      List<String> items = const [],
      bool isLoading = false,
      String? error,
      Future<void> Function()? onRefresh,
    }) =>
        _app(AppRefreshableList<String>(
          items: items,
          isLoading: isLoading,
          errorMessage: error,
          onRefresh: onRefresh ?? () async {},
          itemBuilder: (_, item, __) => ListTile(title: Text(item)),
        ));

    testWidgets('shows skeletons while loading', (tester) async {
      await tester.pumpWidget(list(isLoading: true));
      expect(find.byType(AppSkeletonList), findsOneWidget);
    });

    testWidgets('shows the empty state', (tester) async {
      await tester.pumpWidget(list());
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('shows the error state', (tester) async {
      await tester.pumpWidget(list(error: 'Network down'));
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text('Network down'), findsOneWidget);
    });

    testWidgets('renders items and refreshes on pull', (tester) async {
      var refreshed = false;
      await tester.pumpWidget(list(
        items: ['A', 'B'],
        onRefresh: () async => refreshed = true,
      ));

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);

      await tester.fling(find.text('A'), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(refreshed, isTrue);
    });
  });
}
