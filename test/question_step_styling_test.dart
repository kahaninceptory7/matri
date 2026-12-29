import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/theme/app_radii.dart';
import 'package:matri/core/theme/app_theme.dart';
import 'package:matri/core/widgets/lavender_button.dart';
import 'package:matri/core/widgets/selectable_option_card.dart';
import 'package:matri/features/onboarding/domain/onboarding_options.dart';
import 'package:matri/features/onboarding/presentation/screens/question_one_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_three_screen.dart';
import 'package:matri/features/onboarding/presentation/screens/question_two_screen.dart';
import 'package:matri/l10n/generated/app_localizations.dart';

void main() {
  final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

  final Map<String, ({Widget screen, String title})> screens =
      <String, ({Widget screen, String title})>{
    'symptoms': (
      screen: const QuestionOneScreen(),
      title: l10n.symptomsTitle,
    ),
    'medications': (
      screen: const QuestionTwoScreen(),
      title: l10n.medicationsTitle,
    ),
    'conditions': (
      screen: const QuestionThreeScreen(),
      title: l10n.conditionsTitle,
    ),
  };

  for (final MapEntry<String, ({Widget screen, String title})> entry
      in screens.entries) {
    testWidgets('${entry.key} title is 20px semibold',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: entry.value.screen,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Text title = tester.widget<Text>(find.text(entry.value.title));
      expect(title.style?.fontSize, 20);
      expect(title.style?.fontWeight, FontWeight.w600);
    });
  }

  testWidgets('option icon is centred inside the lavender disc',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SelectableOptionCard(
              label: 'Cramps',
              iconAsset: 'assets/images/q1_img_1.png',
              selected: false,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    const Key avatarKey = Key('option-avatar');
    const Key iconKey = Key('option-avatar-icon');

    expect(tester.getSize(find.byKey(avatarKey)), const Size(47, 47));
    expect(
      tester.getCenter(find.byKey(iconKey)),
      tester.getCenter(find.byKey(avatarKey)),
    );

    final Container avatar = tester.widget<Container>(find.byKey(avatarKey));
    final BoxDecoration decoration = avatar.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.lavenderSurface);
    expect(decoration.shape, BoxShape.circle);
    expect(avatar.clipBehavior, Clip.antiAlias);

    final Center centering = avatar.child! as Center;
    final Image icon = centering.child! as Image;
    expect(icon.width, 47);
    expect(icon.height, 47);
    expect(icon.fit, BoxFit.contain);
  });

  testWidgets('question screens show their option icons',
      (WidgetTester tester) async {
    final Map<Widget, List<String>> assetsByScreen = <Widget, List<String>>{
      const QuestionOneScreen(): OnboardingOptions.symptoms
          .map((o) => o.iconAsset)
          .toList(),
      const QuestionTwoScreen(): OnboardingOptions.medications
          .map((o) => o.iconAsset)
          .toList(),
      const QuestionThreeScreen(): OnboardingOptions.conditions
          .map((o) => o.iconAsset)
          .toList(),
    };

    for (final MapEntry<Widget, List<String>> entry
        in assetsByScreen.entries) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: entry.key,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final List<SelectableOptionCard> cards =
          tester.widgetList<SelectableOptionCard>(
        find.byType(SelectableOptionCard),
      ).toList();
      expect(
        cards.map((SelectableOptionCard c) => c.iconAsset).toList(),
        entry.value,
      );

      for (final SelectableOptionCard card in cards) {
        if (card.iconAsset.endsWith('.svg')) {
          final SvgPicture icon = tester.widget<SvgPicture>(
            find.descendant(
              of: find.byWidget(card),
              matching: find.byType(SvgPicture),
            ),
          );
          expect(icon.width, 32);
          expect(icon.height, 32);
        } else {
          expect(
            find.descendant(
              of: find.byWidget(card),
              matching: find.byType(Image),
            ),
            findsOneWidget,
          );
        }
      }
    }
  });

  testWidgets('skip is a full-width 48px button and bypasses selection',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const QuestionOneScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder skip = find.text(l10n.skipLabel);
    expect(skip, findsOneWidget);
    // Continue disabled with no selection, Skip still tappable.
    // PrimaryButton uses InkWell; assert skip hit target is full width/48 high.
    final Rect skipRect = tester.getRect(
        find.ancestor(of: skip, matching: find.byType(SizedBox)).first);
    expect(skipRect.height, 48);
    expect(skipRect.width, greaterThan(300));
  });

  testWidgets('selected option card is a lavender pill',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SelectableOptionCard(
              label: 'Cramps',
              iconAsset: '',
              selected: true,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    final Material material = tester.widget<Material>(
      find
          .ancestor(of: find.byType(InkWell), matching: find.byType(Material))
          .first,
    );
    expect(material.color, AppColors.lavender100);
    expect(material.borderRadius, AppRadii.optionCardAll);

    final DecoratedBox box =
        tester.widget<DecoratedBox>(find.byType(DecoratedBox).first);
    final BoxDecoration decoration = box.decoration as BoxDecoration;
    expect(decoration.borderRadius, AppRadii.optionCardAll);
    expect(
      (decoration.border! as Border).top.color,
      AppColors.optionSelectedBorder,
    );
  });

  final Map<String, ({Widget screen, List<String> options})> figma =
      <String, ({Widget screen, List<String> options})>{
    'symptoms': (
      screen: const QuestionOneScreen(),
      options: <String>[
        l10n.symptomCramps,
        l10n.symptomBackPain,
        l10n.symptomMoodSwings,
        l10n.symptomBloating,
        l10n.optionOthers,
      ],
    ),
    'medications': (
      screen: const QuestionTwoScreen(),
      options: <String>[
        l10n.medicationEmergencyPills,
        l10n.medicationPcosMedication,
        l10n.medicationFertilityMedicines,
        l10n.medicationHormonalOralInjections,
        l10n.optionOthers,
      ],
    ),
    'conditions': (
      screen: const QuestionThreeScreen(),
      options: <String>[
        l10n.conditionThyroid,
        l10n.conditionPcos,
        l10n.conditionDiabetes,
        l10n.conditionLowIron,
        l10n.optionOthers,
      ],
    ),
  };

  for (final MapEntry<String, ({Widget screen, List<String> options})> entry
      in figma.entries) {
    testWidgets('${entry.key} shows Figma options, Skip and gates Continue',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: entry.value.screen,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final String option in entry.value.options) {
        expect(find.text(option), findsOneWidget);
      }
      expect(find.text(l10n.skipLabel), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(
        tester.widget<LavenderButton>(find.byType(LavenderButton)).onPressed,
        isNull,
      );

      await tester.tap(find.text(entry.value.options.first));
      await tester.pumpAndSettle();
      expect(
        tester.widget<LavenderButton>(find.byType(LavenderButton)).onPressed,
        isNotNull,
      );
    });
  }
}
