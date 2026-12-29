import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/height_picker_dialog.dart';
import 'package:matri/features/onboarding/presentation/screens/about_you_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  Future<String?> openDialog(
    WidgetTester tester, {
    String initialHeight = '',
  }) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriHeightPicker(
                  context: context,
                  initialHeight: initialHeight,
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
    return result;
  }

  testWidgets('defaults to 5 ft 2 in and returns it on OK',
      (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriHeightPicker(context: context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(MatriHeightPickerDialog), findsOneWidget);
    expect(find.text('ft'), findsOneWidget);
    expect(find.text('In'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, '5 ft 2 in');
  });

  testWidgets('converts ft/in to cm when scrolling unit wheel to cm',
      (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriHeightPicker(
                  context: context,
                  initialHeight: '5 ft 2 in',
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
      find.byKey(const Key('height-unit-wheel')),
    );
    unitWheel.onSelectedItemChanged!(1);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('height-cm-wheel')), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, '157 cm');
  });

  testWidgets('converts cm back to ft/in when scrolling unit wheel to In',
      (WidgetTester tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showMatriHeightPicker(
                  context: context,
                  initialHeight: '157 cm',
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
      find.byKey(const Key('height-unit-wheel')),
    );
    unitWheel.onSelectedItemChanged!(0);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('height-feet-wheel')), findsOneWidget);
    expect(find.byKey(const Key('height-inches-wheel')), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(result, '5 ft 2 in');
  });

  testWidgets('Cancel closes dialog without returning a value',
      (WidgetTester tester) async {
    final String? result = await openDialog(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(MatriHeightPickerDialog), findsNothing);
    expect(result, isNull);
  });

  testWidgets('AboutYouScreen opens height picker and displays selection',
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

    await tester.ensureVisible(find.byKey(const Key('height-field')));
    await tester.tap(find.byKey(const Key('height-field')));
    await tester.pumpAndSettle();

    expect(find.byType(MatriHeightPickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('5 ft 2 in'), findsOneWidget);
  });
}
