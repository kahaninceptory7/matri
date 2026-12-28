import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/level_slider.dart';
import 'package:matri/features/onboarding/presentation/screens/period_pain_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PeriodPainScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('matches Figma 468:4104 layout and labels',
      (WidgetTester tester) async {
    await pump(tester);

    expect(find.text('4/7'), findsOneWidget);
    expect(find.text(l10n.periodPainTitle), findsOneWidget);
    expect(find.text(l10n.periodDateLabel), findsOneWidget);
    expect(find.text(l10n.crampsDateLabel), findsOneWidget);
    expect(find.text(l10n.levelMedium), findsOneWidget);
    expect(find.text(l10n.levelSevere), findsOneWidget);
    expect(find.text(l10n.startDate), findsNWidgets(2));
    expect(find.text(l10n.endDate), findsNWidgets(2));

    // Figma y minus the 44px status bar.
    expect(tester.getRect(find.text(l10n.periodPainTitle)).top, 97);
    expect(tester.getRect(find.text(l10n.periodDateLabel)).top, 186);
    expect(tester.getRect(find.text(l10n.crampsDateLabel)).top, 395);

    final List<Rect> dateCards = <Rect>[
      for (final int index in <int>[0, 1])
        tester.getRect(find.ancestor(
          of: find.text(l10n.startDate).at(index),
          matching: find.byType(InkWell),
        )),
    ];
    expect(dateCards, <Rect>[
      const Rect.fromLTRB(24, 217, 374, 271),
      const Rect.fromLTRB(24, 426, 374, 476),
    ]);
  });

  testWidgets('both date areas are tappable buttons',
      (WidgetTester tester) async {
    await pump(tester);

    for (final int index in <int>[0, 1]) {
      final Finder button = find.ancestor(
        of: find.text(l10n.startDate).at(index),
        matching: find.byType(InkWell),
      );
      expect(button, findsOneWidget);
      expect(
        tester.getSemantics(button).hasFlag(SemanticsFlag.isButton),
        isTrue,
      );
      await tester.tap(button);
      await tester.pump();
    }
  });

  testWidgets('level sliders drag continuously without snapping',
      (WidgetTester tester) async {
    await pump(tester);

    expect(find.byType(LevelSlider), findsNWidgets(2));
    expect(find.byType(Slider), findsNothing);

    await tester.drag(find.byType(LevelSlider).first, const Offset(-400, 0));
    await tester.pump();
    expect(tester.widget<LevelSlider>(find.byType(LevelSlider).first).value, 0);

    // A partial drag lands on a non-integer value: no snapping to stops.
    await tester.drag(find.byType(LevelSlider).last, const Offset(-37, 0));
    await tester.pump();
    final double pain =
        tester.widget<LevelSlider>(find.byType(LevelSlider).last).value;
    expect(pain, greaterThan(0));
    expect(pain, lessThan(9));
    expect(pain % 1, isNot(0));

    tester.widget<LevelSlider>(find.byType(LevelSlider).last).onChanged(9);
    await tester.pump();
    expect(tester.widget<LevelSlider>(find.byType(LevelSlider).last).value, 9);
  });
}
