import 'package:core_package/core_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {AppThemeConfig? config}) => AppThemeScope(
      config: config ?? AppThemeConfig.fallback(),
      child: MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  testWidgets(
    'AppTextField surfaces the validator error text via the Form',
    (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: AppTextField(
                label: 'Email',
                validator: Validators.compose([
                  Validators.required(),
                  Validators.email(),
                ]),
              ),
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pump();

      expect(find.text('This field is required.'), findsOneWidget);
    },
  );

  group('AppTextField options', () {
    testWidgets('passes multi-line and length settings through',
        (tester) async {
      await tester.pumpWidget(_app(const AppTextField(
        label: 'Notes',
        hintText: 'Write…',
        minLines: 3,
        maxLines: 6,
        maxLength: 100,
      )));

      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.minLines, 3);
      expect(field.maxLines, 6);
      expect(field.keyboardType, TextInputType.multiline);
      expect(find.text('0/100'), findsOneWidget);
      expect(find.text('Write…'), findsOneWidget);
    });

    testWidgets('obscureText forces a single line', (tester) async {
      await tester.pumpWidget(_app(const AppTextField(
        label: 'Password',
        obscureText: true,
        maxLines: 4,
        minLines: 2,
      )));

      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.maxLines, 1);
      expect(field.minLines, isNull);
    });

    testWidgets('calls onSubmitted and applies inputFormatters',
        (tester) async {
      String? submitted;
      await tester.pumpWidget(_app(AppTextField(
        label: 'Phone',
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (v) => submitted = v,
      )));

      await tester.enterText(find.byType(TextFormField), 'a1b2');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      expect(submitted, '12');
    });
  });
}
