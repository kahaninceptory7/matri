import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/terms_footer.dart';
import 'package:matri/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/otp_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void expectTwoLineFooter(WidgetTester tester) {
    expect(find.byType(TermsFooter), findsOneWidget);
    final Text rich = tester.widget<Text>(
      find.descendant(
        of: find.byType(TermsFooter),
        matching: find.byType(Text),
      ),
    );
    final String text = rich.textSpan!.toPlainText();
    expect(
      text,
      '${l10n.termsPrefix}${l10n.termsOfUse}'
      '${l10n.termsMiddle}${l10n.privacyPolicy}',
    );
    expect(l10n.termsPrefix, endsWith('\n'));
  }

  testWidgets('mobile number footer has a tappable Get Help link',
      (WidgetTester tester) async {
    await pumpScreen(tester, const MobileNumberScreen());
    expect(find.byType(TermsFooter), findsNothing);
    expect(
      find.text('${l10n.havingTrouble}${l10n.getHelp}'),
      findsOneWidget,
    );
    final RichText footerText = tester.widget<RichText>(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains(l10n.havingTrouble),
      ),
    );
    final TextSpan root = footerText.text as TextSpan;
    final TextSpan link = (root.children!.single as TextSpan).children!.last as TextSpan;
    expect(link.text, l10n.getHelp);
    expect(link.recognizer, isA<TapGestureRecognizer>());
  });

  testWidgets('verification screen uses the same two-line footer',
      (WidgetTester tester) async {
    await pumpScreen(tester, const OtpScreen());
    expectTwoLineFooter(tester);
  });
}
