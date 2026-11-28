import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_spacing.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/features/onboarding/application/onboarding_notifier.dart';
import 'package:matri/features/onboarding/presentation/screens/mobile_number_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  testWidgets(
      'country picker stays visible, defaults to India and remembers changes',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    Widget buildApp() => ProviderScope(
          parent: container,
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              ...AppLocalizations.localizationsDelegates,
              CountryLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MobileNumberScreen(),
          ),
        );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(container.read(onboardingProvider).countryCode, 'IN');
    expect(find.byType(CountryCodePicker), findsOneWidget);
    expect(find.text('+91'), findsOneWidget);
    // InputDecoration.prefix is faded out while the field is empty; the picker
    // must live in prefixIcon so it stays visible without focusing the field.
    expect(
      find.ancestor(
        of: find.text('+91'),
        matching: find.byType(AnimatedOpacity),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byType(CountryCodePicker),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is Padding &&
              widget.padding == const EdgeInsets.only(left: AppSpacing.lg),
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byType(CountryCodePicker));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Select country'), findsOneWidget);
    expect(find.text('Search country'), findsOneWidget);

    await tester.enterText(
      find.byWidgetPredicate(
        (Widget widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Search country',
      ),
      'United States',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('+1 United States of America'));
    await tester.pumpAndSettle();

    expect(container.read(onboardingProvider).countryCode, 'US');
    expect(find.text('+1'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(container.read(onboardingProvider).countryCode, 'US');
    expect(find.text('+1'), findsOneWidget);
  });
}
