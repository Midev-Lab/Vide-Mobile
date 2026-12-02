import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vide/core/theme/theme.dart';
import 'package:vide/shared/widgets/app_draggable_sheet.dart';

void main() {
  for (final size in const [Size(360, 800), Size(420, 1000)]) {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      testWidgets(
        'shared sheet snaps and dismisses at ${size.width.toInt()}x${size.height.toInt()} in ${theme.brightness.name} mode',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Center(
                  child: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => unawaited(
                        showAppSheet<void>(
                          context: context,
                          initialSize: 0.5,
                          maxSize: 0.92,
                          minSize: 0.25,
                          snapSizes: const [0.5, 0.92],
                          header: const Text('Test sheet header'),
                          bodyBuilder: (context, controller) => Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var index = 0; index < 20; index++)
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Text('Item $index'),
                                ),
                            ],
                          ),
                        ),
                      ),
                      child: const Text('Open shared sheet'),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Open shared sheet'));
          await tester.pumpAndSettle();

          final header = find.text('Test sheet header');
          final handle = find.byKey(const Key('app-sheet-handle'));
          expect(header, findsOneWidget);
          expect(handle, findsOneWidget);
          final initialTop = tester.getTopLeft(header).dy;

          await tester.drag(handle, const Offset(0, -500));
          await tester.pumpAndSettle();
          final expandedTop = tester.getTopLeft(header).dy;
          expect(expandedTop, lessThan(initialTop - 100));

          final lastItem = find.text('Item 19');
          await tester.ensureVisible(lastItem);
          expect(lastItem, findsOneWidget);

          await tester.drag(handle, const Offset(0, 800));
          await tester.pumpAndSettle();
          expect(find.text('Test sheet header'), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
