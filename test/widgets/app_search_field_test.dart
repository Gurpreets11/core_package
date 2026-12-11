import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {AppThemeConfig? config}) => AppThemeScope(
      config: config ?? AppThemeConfig.fallback(),
      child: MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  group('AppSearchField', () {
    testWidgets('calls onChanged after the debounce delay', (tester) async {
      final received = <String>[];
      await tester.pumpWidget(
        wrap(
          AppSearchField(
            onChanged: received.add,
            debounceDuration: const Duration(milliseconds: 50),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'leads');
      expect(received, isEmpty);

      await tester.pump(const Duration(milliseconds: 100));
      expect(received, ['leads']);
    });

    testWidgets('only fires once for rapid typing within the debounce window', (
      tester,
    ) async {
      final received = <String>[];
      await tester.pumpWidget(
        wrap(
          AppSearchField(
            onChanged: received.add,
            debounceDuration: const Duration(milliseconds: 50),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'l');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.enterText(find.byType(TextField), 'le');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.enterText(find.byType(TextField), 'lea');
      await tester.pump(const Duration(milliseconds: 100));

      expect(received, ['lea']);
    });

    testWidgets('the clear button appears once text is entered and clears it', (
      tester,
    ) async {
      final received = <String>[];
      await tester.pumpWidget(
        wrap(
          AppSearchField(
            onChanged: received.add,
            debounceDuration: const Duration(milliseconds: 10),
          ),
        ),
      );

      expect(find.byIcon(Icons.clear), findsNothing);

      await tester.enterText(find.byType(TextField), 'lea');
      await tester.pump();
      expect(find.byIcon(Icons.clear), findsOneWidget);

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.text('lea'), findsNothing);
      expect(received.last, '');
    });
  });

  group('AppSearchField controller and submit', () {
    testWidgets('works with an external controller and clear button',
        (tester) async {
      final controller = TextEditingController(text: 'acme');
      addTearDown(controller.dispose);
      final changes = <String>[];
      var cleared = false;

      await tester.pumpWidget(_app(AppSearchField(
        controller: controller,
        onChanged: changes.add,
        onCleared: () => cleared = true,
      )));

      expect(find.byIcon(Icons.clear), findsOneWidget);
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(changes, ['']);
      expect(cleared, isTrue);
    });

    testWidgets('onSubmitted fires immediately and cancels the debounce',
        (tester) async {
      final changes = <String>[];
      String? submitted;

      await tester.pumpWidget(_app(AppSearchField(
        onChanged: changes.add,
        onSubmitted: (v) => submitted = v,
      )));

      await tester.enterText(find.byType(TextField), 'lead');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump(const Duration(seconds: 1));

      expect(submitted, 'lead');
      expect(changes, isEmpty);
    });
  });
}
