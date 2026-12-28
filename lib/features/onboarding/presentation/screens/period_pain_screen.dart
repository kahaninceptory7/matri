import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/level_slider.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/onboarding_step.dart';

/// Screen 4 — period & pain details (step 4/7, Figma `468:4104`).
///
/// Date areas are tappable placeholders whose popups will be wired later.
class PeriodPainScreen extends ConsumerStatefulWidget {
  const PeriodPainScreen({super.key});

  @override
  ConsumerState<PeriodPainScreen> createState() => _PeriodPainScreenState();
}

class _PeriodPainScreenState extends ConsumerState<PeriodPainScreen> {
  // 0 = Low, 1 = Medium, 2 = High. Flow has 5 stops, pain has 10.
  double _flow = 1;
  double _pain = 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(onboardingProvider.notifier).setStep(OnboardingSteps.periodPain);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle labelStyle = AppTypography.fieldLabel16.copyWith(
      fontFamily: AppTypography.poppins,
      fontSize: 16,
      height: 27 / 16,
      fontWeight: FontWeight.w500,
      color: AppColors.black,
    );
    return OnboardingPopScope(
      child: OnboardingScaffold(
        horizontalPadding: 19,
        header: OnboardingProgressBar(
          step: OnboardingSteps.periodPain,
          totalSteps: OnboardingSteps.total,
          routePath: AppRoutes.periodPain,
          backSemanticsLabel: l10n.backButtonLabel,
          onBack: () => handleOnboardingBack(context, ref, didPop: false),
        ),
        body: Padding(
          padding: const EdgeInsets.only(left: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: SizedBox(
                  width: 335,
                  child: Text(
                    l10n.periodPainTitle,
                    maxLines: 2,
                    style: AppTypography.heading24.copyWith(
                      fontFamily: AppTypography.poppins,
                      fontSize: 20,
                      height: 30 / 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 29),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: SizedBox(
                    height: 27,
                    child: Text(l10n.periodDateLabel, style: labelStyle)),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 350,
                child: _DateRangeCard(
                  height: 54,
                  semanticsLabel: l10n.periodDateLabel,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 350,
                child: _LevelCard(
                  title: l10n.flowLevel,
                  valueLabel: l10n.levelMedium,
                  value: _flow,
                  max: 4,
                  tickCount: 5,
                  iconAsset: 'assets/images/ic_symptom_cramps.png',
                  onChanged: (double v) => setState(() => _flow = v),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                  height: 27,
                  child: Text(l10n.crampsDateLabel, style: labelStyle)),
              const SizedBox(height: 4),
              SizedBox(
                width: 350,
                child: _DateRangeCard(
                  height: 50,
                  semanticsLabel: l10n.crampsDateLabel,
                ),
              ),
              const SizedBox(height: 13),
              SizedBox(
                width: 350,
                child: _LevelCard(
                  title: l10n.painIntensity,
                  valueLabel: l10n.levelSevere,
                  value: _pain,
                  max: 9,
                  tickCount: 10,
                  iconAsset: 'assets/images/ic_symptom_back_pain.png',
                  onChanged: (double v) => setState(() => _pain = v),
                ),
              ),
            ],
          ),
        ),
        bottom: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: LavenderButton(
            label: l10n.continueLabel,
            onPressed: () => context.push(AppRoutes.questionOne),
          ),
        ),
        footer: Text(
          l10n.periodPainNote,
          textAlign: TextAlign.center,
          style: AppTypography.subtitle14.copyWith(
            fontFamily: AppTypography.poppins,
            fontSize: 14,
            height: 21 / 14,
            color: AppColors.black,
          ),
        ),
      ),
    );
  }
}

class _DateRangeCard extends StatelessWidget {
  const _DateRangeCard({
    required this.height,
    required this.semanticsLabel,
  });

  final double height;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    const BorderRadius radius = BorderRadius.all(Radius.circular(12));
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle style = AppTypography.subtitle14.copyWith(
      fontFamily: AppTypography.poppins,
      fontSize: 14,
      height: 20 / 14,
      color: AppColors.neutral600,
    );
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticsLabel,
      child: SizedBox(
        height: height,
        child: Material(
          color: AppColors.levelCardSurface,
          borderRadius: radius,
          child: InkWell(
            // Popup wiring comes later; the date areas stay tappable now.
            onTap: () {},
            borderRadius: radius,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColors.levelCardBorder),
              ),
              padding: const EdgeInsets.fromLTRB(19, 0, 17, 0),
              child: Row(
                children: [
                  Image.asset('assets/images/ic_calendar.png',
                      width: 20, height: 22, excludeFromSemantics: true),
                  const SizedBox(width: 23),
                  Expanded(flex: 88, child: Text(l10n.startDate, style: style)),
                  Container(width: 28, height: 1, color: AppColors.neutral950),
                  Expanded(
                    flex: 121,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 21),
                      child: Text(l10n.endDate, style: style),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Image.asset('assets/images/ic_chevron_down.png',
                      width: 20, height: 20, excludeFromSemantics: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.max,
    required this.tickCount,
    required this.iconAsset,
    required this.onChanged,
  });

  final String title;
  final String valueLabel;
  final double value;
  final double max;
  final int tickCount;
  final String iconAsset;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      decoration: BoxDecoration(
        color: AppColors.levelCardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.levelCardBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          const SizedBox(height: 16),
          SizedBox(
            height: 26,
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: AppTypography.fieldLabel16.copyWith(
                        fontFamily: AppTypography.poppins,
                        fontSize: 16,
                        height: 20 / 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutral600,
                      ),
                    ),
                  ),
                ),
                // Static placeholder icon until the level SVGs are wired.
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.optionBorder),
                  ),
                  child: Center(
                    child: Image.asset(
                      iconAsset,
                      width: 16,
                      height: 16,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 70,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.neutral500),
                  ),
                  child: Text(
                    valueLabel,
                    style: AppTypography.subtitle14.copyWith(
                      fontFamily: AppTypography.poppins,
                      fontSize: 12,
                      height: 16 / 12,
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          LevelSlider(
            value: value,
            max: max,
            tickCount: tickCount,
            semanticLabel: title,
            onChanged: onChanged,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
