import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
import 'package:matri/core/widgets/level_slider.dart';
import 'package:matri/core/widgets/matri_date_range_picker_dialog.dart';
import 'package:matri/features/onboarding/presentation/screens/period_pain_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final FontLoader loader = FontLoader('Poppins')
      ..addFont(rootBundle.load('assets/fonts/poppins_regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/poppins_medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/poppins_semibold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/poppins_bold.ttf'));
    await loader.load();
  });

  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(393, 852),
    double? textScale,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    if (textScale != null) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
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

  Finder svgByAsset(String asset) => find.byWidgetPredicate(
        (Widget w) =>
            w is SvgPicture &&
            w.bytesLoader is SvgAssetLoader &&
            (w.bytesLoader as SvgAssetLoader).assetName == asset,
      );

  Text textOf(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text));

  test('Figma 468:4104 strings and color tokens', () {
    expect(l10n.periodPainTitle, 'What are your periods usually like?');
    expect(l10n.periodDateLabel, 'When do you usually get your period?');
    expect(l10n.crampsDateLabel, 'When do you usually get cramps?');
    expect(l10n.flowVeryLight, 'Very Light');
    expect(l10n.flowLight, 'Light');
    expect(l10n.flowMedium, 'Medium');
    expect(l10n.flowHeavy, 'Heavy');
    expect(l10n.flowVeryHeavy, 'Very Heavy');
    expect(l10n.painVeryMild, 'Very Mild');
    expect(l10n.painMild, 'Mild');
    expect(l10n.painModerate, 'Moderate');
    expect(l10n.painSevere, 'Severe');
    expect(l10n.painVerySevere, 'Very Severe');
    expect(l10n.periodPainNote, isNotEmpty);
    expect(AppColors.dateCardSurface, const Color(0x52C294EC));
    expect(AppColors.flowCardSurface, const Color(0xFFF2E7FA));
    expect(AppColors.continueButtonSurface, const Color(0xFFDDCAF0));
    expect(AppColors.dateValueHint, const Color(0xCC000000));
    expect(AppColors.flowLevelLabel, const Color(0xFF615E64));
  });

  testWidgets('matches Figma 468:4104 layout and labels',
      (WidgetTester tester) async {
    await pump(tester);

    expect(find.text('4/7'), findsOneWidget);
    expect(textOf(tester, l10n.periodPainTitle).style!.fontSize, 20);
    expect(textOf(tester, l10n.periodPainTitle).style!.fontWeight,
        FontWeight.w700);
    expect(textOf(tester, l10n.periodPainTitle).style!.height, 1.5);
    expect(textOf(tester, l10n.periodPainTitle).style!.color, AppColors.black);

    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Severe'), findsOneWidget);
    expect(find.text(l10n.startDate), findsNWidgets(2));
    expect(find.text(l10n.endDate), findsNWidgets(2));

    final Rect titleRect = tester.getRect(find.text(l10n.periodPainTitle));
    expect(titleRect.left, 34);
    expect(titleRect.top, 97);
    expect(titleRect.width, 335);
    expect(titleRect.height, 60);

    expect(tester.getRect(find.text(l10n.periodDateLabel)).left, 28);
    expect(tester.getRect(find.text(l10n.periodDateLabel)).top, 186);
    expect(tester.getRect(find.text(l10n.periodDateLabel)).height, 24);
    expect(tester.getRect(find.text(l10n.crampsDateLabel)).left, 24);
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

    for (int i = 0; i < 2; i++) {
      final Text start = tester.widget<Text>(find.text(l10n.startDate).at(i));
      expect(start.style!.fontSize, 15);
      expect(start.style!.fontWeight, FontWeight.w400);
      expect(start.style!.color, AppColors.dateValueHint);
      final Material mat = tester.widget<Material>(find
          .ancestor(
            of: find.text(l10n.startDate).at(i),
            matching: find.byType(Material),
          )
          .first);
      expect(mat.color, AppColors.dateCardSurface);
      final RoundedRectangleBorder shape = mat.shape! as RoundedRectangleBorder;
      final BorderRadiusGeometry br = shape.borderRadius;
      expect(br.resolve(TextDirection.ltr).topLeft,
          const Radius.elliptical(21.157266, 24.450363));
      expect(br.resolve(TextDirection.ltr).bottomLeft, Radius.zero);
    }

    expect(tester.getRect(find.byKey(const Key('flow-level-card'))),
        const Rect.fromLTRB(24, 281, 374, 375));
    expect(tester.getRect(find.byKey(const Key('pain-level-card'))),
        const Rect.fromLTRB(24, 489, 374, 583));
    expect(
        textOf(tester, l10n.flowLevel).style!.color, AppColors.flowLevelLabel);
    expect(
        textOf(tester, l10n.painIntensity).style!.color, AppColors.placeholder);

    expect(tester.getRect(find.byKey(const Key('flow-level-pill'))),
        const Rect.fromLTRB(290, 290, 364, 309));
    expect(tester.getRect(find.byKey(const Key('pain-level-pill'))),
        const Rect.fromLTRB(290, 501, 364, 520));
    for (final String label in <String>['Medium', 'Severe']) {
      final TextStyle style = textOf(tester, label).style!;
      expect(style.fontSize, 12);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.fontStyle, FontStyle.italic);
      expect(style.color, AppColors.black);
    }

    expect(tester.getRect(find.byKey(const Key('flow-level-badge'))),
        const Rect.fromLTRB(188, 315, 210, 334));
    expect(tester.getRect(find.byKey(const Key('pain-level-badge'))),
        const Rect.fromLTRB(186, 518, 212, 539));
    expect(svgByAsset('assets/svgs/flow-moderate.svg'), findsOneWidget);
    expect(svgByAsset('assets/svgs/pain-severe.svg'), findsOneWidget);
    expect(svgByAsset('assets/images/figma_period_calendar.svg'),
        findsNWidgets(2));
    expect(svgByAsset('assets/images/figma_period_arrow_down.svg'),
        findsNWidgets(2));

    final List<Rect> sliders = <Rect>[
      tester.getRect(find.byType(LevelSlider).first),
      tester.getRect(find.byType(LevelSlider).last),
    ];
    expect(sliders, <Rect>[
      const Rect.fromLTRB(45, 332, 349, 364),
      const Rect.fromLTRB(42, 541, 346, 573),
    ]);

    final LavenderButton button =
        tester.widget<LavenderButton>(find.byType(LavenderButton));
    expect(tester.getRect(find.byType(LavenderButton)),
        const Rect.fromLTRB(33, 693, 360, 741));
    expect(button.color, AppColors.continueButtonSurface);
    expect(button.fontWeight, FontWeight.w500);
    expect(button.textColor, AppColors.black);

    final Text note = textOf(tester, l10n.periodPainNote);
    expect(note.style!.fontWeight, FontWeight.w500);
    expect(note.style!.fontSize, 14);
    expect(note.style!.color, AppColors.black);
    expect(tester.getSize(find.text(l10n.periodPainNote)), const Size(272, 42));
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
      await tester.pumpAndSettle();
      expect(find.byType(MatriDateRangePickerDialog), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, l10n.cancelLabel));
      await tester.pumpAndSettle();
      expect(find.byType(MatriDateRangePickerDialog), findsNothing);
    }
  });

  testWidgets('flow slider snaps to 5 ticks and updates its label',
      (WidgetTester tester) async {
    await pump(tester);
    final Finder flowSlider = find.byType(LevelSlider).first;
    expect(tester.widget<LevelSlider>(flowSlider).value, 2);

    final List<String> labels = <String>[
      l10n.flowVeryLight,
      l10n.flowLight,
      l10n.flowMedium,
      l10n.flowHeavy,
      l10n.flowVeryHeavy,
    ];
    final List<String> icons = <String>[
      'assets/svgs/flow-very-low.svg',
      'assets/svgs/flow-low.svg',
      'assets/svgs/flow-moderate.svg',
      'assets/svgs/flow-high.svg',
      'assets/svgs/flow-very-high.svg',
    ];
    final Rect r = tester.getRect(flowSlider);
    for (int i = 0; i < 5; i++) {
      await tester.tapAt(Offset(r.left + 8 + i * 72, r.center.dy));
      await tester.pumpAndSettle();
      expect(tester.widget<LevelSlider>(flowSlider).value, i.toDouble());
      expect(find.text(labels[i]), findsOneWidget);
      expect(svgByAsset(icons[i]), findsOneWidget);
      expect(tester.takeException(), isNull);
      final Rect pill =
          tester.getRect(find.byKey(const Key('flow-level-pill')));
      final Rect textRect = tester.getRect(find.text(labels[i]));
      expect(pill.width, greaterThanOrEqualTo(74));
      expect(pill.right, 364);
      expect(textRect.left, greaterThanOrEqualTo(pill.left));
      expect(textRect.right, lessThanOrEqualTo(pill.right));
      expect(
          pill.left,
          greaterThanOrEqualTo(
              tester.getRect(find.text(l10n.flowLevel)).right));
    }
  });

  testWidgets(
      'pain slider snaps to 10 ticks with paired labels and growing pill',
      (WidgetTester tester) async {
    await pump(tester);
    final Finder painSlider = find.byType(LevelSlider).last;
    expect(tester.widget<LevelSlider>(painSlider).value, 6);

    final List<String> labels = <String>[
      l10n.painVeryMild,
      l10n.painMild,
      l10n.painModerate,
      l10n.painSevere,
      l10n.painVerySevere,
    ];
    final List<String> icons = <String>[
      'assets/svgs/pain-very-mild.svg',
      'assets/svgs/pain-mild.svg',
      'assets/svgs/pain-moderate.svg',
      'assets/svgs/pain-severe.svg',
      'assets/svgs/pain-very-severe.svg',
    ];
    final Rect r = tester.getRect(painSlider);
    double widestSeen = 0;
    for (int i = 0; i < 10; i++) {
      await tester.tapAt(Offset(r.left + 8 + i * 32, r.center.dy));
      await tester.pumpAndSettle();
      expect(tester.widget<LevelSlider>(painSlider).value, i.toDouble());
      expect(find.text(labels[i ~/ 2]), findsOneWidget);
      expect(svgByAsset(icons[i ~/ 2]), findsOneWidget);
      expect(tester.takeException(), isNull);
      final Rect pill =
          tester.getRect(find.byKey(const Key('pain-level-pill')));
      final Rect textRect = tester.getRect(find.text(labels[i ~/ 2]));
      expect(pill.width, greaterThanOrEqualTo(74));
      expect(pill.right, 364);
      expect(textRect.left, greaterThanOrEqualTo(pill.left));
      expect(textRect.right, lessThanOrEqualTo(pill.right));
      expect(
          pill.left,
          greaterThanOrEqualTo(
              tester.getRect(find.text(l10n.painIntensity)).right));
      if (pill.width > widestSeen) widestSeen = pill.width;
    }
    expect(widestSeen, greaterThan(74));
  });

  testWidgets('fits 320x640 at 1.3x text with pinned reachable Continue',
      (WidgetTester tester) async {
    await pump(tester, size: const Size(320, 640), textScale: 1.3);

    expect(tester.takeException(), isNull);
    final Rect btn = tester.getRect(find.byType(LavenderButton));
    expect(btn.left, greaterThanOrEqualTo(0));
    expect(btn.right, lessThanOrEqualTo(320));
    expect(btn.top, greaterThanOrEqualTo(0));
    expect(btn.bottom, lessThanOrEqualTo(640));

    for (int i = 0; i < 2; i++) {
      final Rect card = tester.getRect(
          find.byKey(Key(i == 0 ? 'flow-level-card' : 'pain-level-card')));
      final Rect slider = tester.getRect(i == 0
          ? find.byType(LevelSlider).first
          : find.byType(LevelSlider).last);
      expect(slider.left, greaterThanOrEqualTo(card.left));
      expect(slider.right, lessThanOrEqualTo(card.right));
    }

    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -300));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(LavenderButton)), btn);
  });
}
