import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {AppThemeConfig? config}) => AppThemeScope(
      config: config ?? AppThemeConfig.fallback(),
      child: MaterialApp(home: Scaffold(body: child)),
    );

/// Pumps an app and returns a context that can open dialogs/sheets.
Future<BuildContext> _context(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(_app(Builder(builder: (c) {
    ctx = c;
    return const SizedBox();
  })));
  return ctx;
}

void main() {
  group('AppDialogs', () {
    testWidgets('showFormDialog validates before submitting', (tester) async {
      final ctx = await _context(tester);
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var submits = 0;
      String? result;

      AppDialogs.showFormDialog<String>(
        ctx,
        title: 'Rename',
        builder: (_) => AppTextField(
          label: 'Name',
          controller: controller,
          validator: Validators.required(message: 'Required'),
        ),
        onSubmit: () async {
          submits++;
          return controller.text;
        },
      ).then((v) => result = v);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
      expect(submits, 0);

      await tester.enterText(find.byType(TextFormField), 'Acme');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(submits, 1);
      expect(result, 'Acme');
      expect(find.text('Rename'), findsNothing);
    });

    testWidgets('showStatus shows the tone icon and closes', (tester) async {
      final ctx = await _context(tester);

      AppDialogs.showStatus(
        ctx,
        title: 'Ticket Submitted!',
        message: 'We will reply soon.',
        buttonLabel: 'Done',
      );
      await tester.pumpAndSettle();

      expect(find.text('Ticket Submitted!'), findsOneWidget);
      expect(find.text('We will reply soon.'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Ticket Submitted!'), findsNothing);
    });

    testWidgets('showActionSheet applies iconColor', (tester) async {
      final ctx = await _context(tester);

      AppDialogs.showActionSheet<String>(
        ctx,
        items: const [
          AppActionSheetItem(
            label: 'WhatsApp',
            value: 'wa',
            icon: Icons.chat,
            iconColor: Colors.green,
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(tester.widget<Icon>(find.byIcon(Icons.chat)).color, Colors.green);
    });
  });
}
