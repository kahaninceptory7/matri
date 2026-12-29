import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/weight_picker_dialog.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('defaults to 132.2 lb and returns it on OK',
      (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriWeightPicker(context: context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(MatriWeightPickerDialog), findsOneWidget);
    expect(find.text('lb'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, '132.2 lb');
  });

  testWidgets('hides .0 when decimal is zero', (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriWeightPicker(
                  context: context,
                  initialWeight: '60 kg',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, '60 kg');
  });

  testWidgets('converts lb to kg and back via unit wheel',
      (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriWeightPicker(
                  context: context,
                  initialWeight: '132.2 lb',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final ListWheelScrollView unitWheel = tester.widget<ListWheelScrollView>(
      find.byKey(const Key('weight-unit-wheel')),
    );
    unitWheel.onSelectedItemChanged!(1);
    await tester.pumpAndSettle();

    final Text wholeText = tester.widget<Text>(find.text('60'));
    final Opacity wholeOpacity = tester.widget<Opacity>(
      find.ancestor(of: find.text('60'), matching: find.byType(Opacity)).first,
    );
    expect(wholeText.style!.fontSize, 22);
    expect(wholeOpacity.opacity, 1.0);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, '60 kg');
  });

  testWidgets('AboutYouScreen opens weight picker and displays selection',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AboutYouScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('weight-field')));
    await tester.tap(find.byKey(const Key('weight-field')));
    await tester.pumpAndSettle();

    expect(find.byType(MatriWeightPickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('132.2 lb'), findsOneWidget);
  });
}
