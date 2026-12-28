import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vide/features/auth/shared/auth_screen_widgets.dart';
import 'package:vide/theme.dart';
import 'package:vide/widgets/app_icon.dart';
import 'package:vide/widgets/full_screen_texture_background.dart';

void main() {
  testWidgets('terms tick animates and policy links do not toggle it', (
    tester,
  ) async {
    var accepted = false;
    var termsTaps = 0;
    var privacyTaps = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AuthTermsRow(
              accepted: accepted,
              onChanged: (value) => setState(() => accepted = value),
              onTermsTap: () => termsTaps++,
              onPrivacyTap: () => privacyTaps++,
            ),
          ),
        ),
      ),
    );

    final unchecked = tester.widget<AppIcon>(
      find.byKey(const Key('auth-terms-tick-false')),
    );
    expect(unchecked.color, AppColors.light.line);

    await tester.tap(find.text('Terms'));
    await tester.pumpAndSettle();
    expect(termsTaps, 1);
    expect(accepted, isFalse);

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(privacyTaps, 1);
    expect(accepted, isFalse);

    await tester.tap(find.byKey(const Key('auth-terms-accept-label')));
    await tester.pump();
    expect(accepted, isTrue);
    final checked = tester.widget<AppIcon>(
      find.byKey(const Key('auth-terms-tick-true')),
    );
    expect(checked.color, AppColors.light.green);
  });

  testWidgets('auth sheet expansion keeps the logo inside the hero', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewPadding);
    tester.view.viewPadding = const FakeViewPadding(top: 60);

    for (final size in const [Size(375, 667), Size(430, 932)]) {
      tester.view.physicalSize = size;

      await _pumpAuthLayout(
        tester,
        formHeight: 160,
        profile: AuthSheetProfile.signIn,
      );
      final heroRect = tester.getRect(find.byType(FullScreenTextureBackground));
      final signInLogoTop = tester.getTopLeft(
        find.byKey(const ValueKey('auth-wordmark')),
      );
      final signInSheetTop = tester
          .getTopLeft(find.byKey(const Key('auth-sheet-surface')))
          .dy;

      expect(heroRect.top, 0);
      expect(heroRect.size, size);
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
            )
            .value,
        SystemUiOverlayStyle.light,
      );
      expect(signInLogoTop.dy, greaterThanOrEqualTo(0));
      expect(
        tester.getRect(find.byKey(const ValueKey('auth-wordmark'))).bottom,
        lessThanOrEqualTo(signInSheetTop),
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ColoredBox && widget.color == AppColors.light.green,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await _pumpAuthLayout(
        tester,
        formHeight: 1200,
        profile: AuthSheetProfile.createAccount,
      );
      final initialCreateSheetTop = tester
          .getTopLeft(find.byKey(const Key('auth-sheet-surface')))
          .dy;
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      final createAccountLogoTop = tester.getTopLeft(
        find.byKey(const ValueKey('auth-wordmark')),
      );
      final createAccountSheetTop = tester
          .getTopLeft(find.byKey(const Key('auth-sheet-surface')))
          .dy;

      expect(createAccountLogoTop.dy, greaterThanOrEqualTo(0));
      expect(
        tester.getRect(find.byKey(const ValueKey('auth-wordmark'))).bottom,
        lessThanOrEqualTo(createAccountSheetTop),
      );
      expect(createAccountSheetTop, lessThan(initialCreateSheetTop));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('auth sheet and logo stay visible when the keyboard opens', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 667);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await _pumpAuthLayout(
      tester,
      formHeight: 1200,
      profile: AuthSheetProfile.createAccount,
    );
    final heroRect = tester.getRect(find.byType(FullScreenTextureBackground));
    final sheetTop = tester
        .getTopLeft(find.byKey(const Key('auth-sheet-surface')))
        .dy;

    final heroImage = tester.widget<Image>(
      find.byKey(const ValueKey('auth-background-image')),
    );
    expect(heroImage.fit, BoxFit.cover);
    expect(heroImage.alignment, Alignment.topCenter);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(FullScreenTextureBackground)), heroRect);
    final keyboardLogoRect = tester.getRect(
      find.byKey(const ValueKey('auth-wordmark')),
    );
    expect(keyboardLogoRect.top, greaterThanOrEqualTo(0));
    expect(
      keyboardLogoRect.bottom,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byKey(const Key('auth-sheet-surface'))).dy,
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('auth-sheet-surface'))).dy,
      lessThan(sheetTop),
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpAuthLayout(
  WidgetTester tester, {
  required double formHeight,
  AuthSheetProfile profile = AuthSheetProfile.content,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: AuthScreenLayout(
        profile: profile,
        child: SizedBox(height: formHeight),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
