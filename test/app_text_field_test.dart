import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_text_field.dart';

void main() {
  testWidgets('typed input uses the body text style', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: AppTextField()),
      ),
    );

    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(
      textField.style,
      AppTextStyles.uiBody.copyWith(color: AppColors.light.ink),
    );
  });
}
