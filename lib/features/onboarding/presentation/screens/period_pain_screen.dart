import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/onboarding_navigation.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/lavender_button.dart';
import '../../../../core/widgets/level_slider.dart';
import '../../../../core/widgets/matri_date_range_picker_dialog.dart';
import '../../../../core/widgets/onboarding_progress_bar.dart';
import '../../../../core/widgets/onboarding_scaffold.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_notifier.dart';
import '../../domain/onboarding_step.dart';

/// Screen 4 — period & pain details (step 4/7, Figma `468:4104`).
///
/// The period and cramps date bars each open a rounded date-range calendar popup.
class PeriodPainScreen extends ConsumerStatefulWidget {
  const PeriodPainScreen({super.key});

  @override
  ConsumerState<PeriodPainScreen> createState() => _PeriodPainScreenState();
}

class _PeriodPainScreenState extends ConsumerState<PeriodPainScreen> {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static const List<String> _flowIcons = <String>[
    'assets/svgs/flow-very-low.svg',
    'assets/svgs/flow-low.svg',
    'assets/svgs/flow-moderate.svg',
    'assets/svgs/flow-high.svg',
    'assets/svgs/flow-very-high.svg',
  ];
  static const List<String> _painIcons = <String>[
    'assets/svgs/pain-very-mild.svg',
    'assets/svgs/pain-mild.svg',
    'assets/svgs/pain-moderate.svg',
    'assets/svgs/pain-severe.svg',
    'assets/svgs/pain-very-severe.svg',
  ];

  double _flow = 2;
  double _pain = 6;
  bool _isPickingRange = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(onboardingProvider.notifier).setStep(OnboardingSteps.periodPain);
    });
  }

  static DateTimeRange? _savedRange(
      String startText, String endText, DateTime firstDate, DateTime lastDate) {
    if (startText.isEmpty || endText.isEmpty) return null;
    try {
      final DateTime start = _dateFormat.parseStrict(startText);
      final DateTime end = _dateFormat.parseStrict(endText);
      if (start.isBefore(firstDate) ||
          end.isAfter(lastDate) ||
          start.isAfter(end)) {
        return null;
      }
      return DateTimeRange(start: start, end: end);
    } on FormatException {
      return null;
    }
  }

  Future<void> _pickRange({
    required String startText,
    required String endText,
    required void Function(String start, String end) onSave,
  }) async {
    if (_isPickingRange) return;
    _isPickingRange = true;
    try {
      final AppLocalizations l10n = AppLocalizations.of(context);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime firstDate = DateTime(now.year - 2, now.month, now.day);
      final DateTimeRange? initialRange =
          _savedRange(startText, endText, firstDate, today);

      final DateTimeRange? picked = await showMatriDateRangePicker(
        context: context,
        initialDateRange: initialRange,
        firstDate: firstDate,
        lastDate: today,
        confirmText: l10n.okLabel,
        cancelText: l10n.cancelLabel,
      );
      if (!mounted || picked == null) return;

      onSave(_dateFormat.format(picked.start), _dateFormat.format(picked.end));
    } finally {
      _isPickingRange = false;
    }
  }

  void _pickPeriodRange() {
    final s = ref.read(onboardingProvider);
    _pickRange(
      startText: s.periodStartDate,
      endText: s.periodEndDate,
      onSave: ref.read(onboardingProvider.notifier).setPeriodDateRange,
    );
  }

  void _pickCrampsRange() {
    final s = ref.read(onboardingProvider);
    _pickRange(
      startText: s.crampsStartDate,
      endText: s.crampsEndDate,
      onSave: ref.read(onboardingProvider.notifier).setCrampsDateRange,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final dates = ref.watch(onboardingProvider.select((s) => (
          periodStart: s.periodStartDate,
          periodEnd: s.periodEndDate,
          crampsStart: s.crampsStartDate,
          crampsEnd: s.crampsEndDate,
        )));
    final List<String> flowLabels = <String>[
      l10n.flowVeryLight,
      l10n.flowLight,
      l10n.flowMedium,
      l10n.flowHeavy,
      l10n.flowVeryHeavy,
    ];
    final List<String> painLabels = <String>[
      l10n.painVeryMild,
      l10n.painMild,
      l10n.painModerate,
      l10n.painSevere,
      l10n.painVerySevere,
    ];
    final TextStyle labelStyle = AppTypography.fieldLabel16.copyWith(
      fontFamily: AppTypography.poppins,
      fontSize: 16,
      height: 1.5,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
      color: AppColors.black,
    );
    return OnboardingPopScope(
      child: OnboardingScaffold(
        horizontalPadding: 20,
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
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 0),
                child: SizedBox(
                  width: 335,
                  child: Text(
                    l10n.periodPainTitle,
                    maxLines: 2,
                    style: AppTypography.heading18,
                  ),
                ),
              ),
              const SizedBox(height: 29),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(l10n.periodDateLabel, style: labelStyle),
              ),
              const SizedBox(height: 7),
              _DateRangeCard(
                cardKey: const Key('period-date-card'),
                height: 54,
                semanticsLabel: l10n.periodDateLabel,
                startText: dates.periodStart,
                endText: dates.periodEnd,
                onTap: _pickPeriodRange,
              ),
              const SizedBox(height: 8),
              _LevelCard(
                cardKey: const Key('flow-level-card'),
                pillKey: const Key('flow-level-pill'),
                badgeKey: const Key('flow-level-badge'),
                title: l10n.flowLevel,
                titleColor: AppColors.flowLevelLabel,
                valueLabel: flowLabels[_flow.round().clamp(0, 4)],
                value: _flow,
                max: 4,
                tickCount: 5,
                cardColor: AppColors.levelCardSurface,
                borderColor: AppColors.lavender200,
                iconAsset: _flowIcons[_flow.round().clamp(0, 4)],
                iconWidth: 22,
                iconHeight: 22,
                badgeWidth: 28,
                badgeHeight: 26,
                badgeTop: 24,
                titleLeft: 14,
                titleTop: 10,
                pillTop: 10,
                sliderLeft: 20,
                sliderTop: 50,
                onChanged: (double v) => setState(() => _flow = v),
              ),
              const SizedBox(height: 20),
              Text(l10n.crampsDateLabel, style: labelStyle),
              const SizedBox(height: 7),
              _DateRangeCard(
                cardKey: const Key('cramps-date-card'),
                height: 54,
                semanticsLabel: l10n.crampsDateLabel,
                startText: dates.crampsStart,
                endText: dates.crampsEnd,
                onTap: _pickCrampsRange,
              ),
              const SizedBox(height: 8),
              _LevelCard(
                cardKey: const Key('pain-level-card'),
                pillKey: const Key('pain-level-pill'),
                badgeKey: const Key('pain-level-badge'),
                title: l10n.painIntensity,
                titleColor: AppColors.placeholder,
                valueLabel: painLabels[_pain.round().clamp(0, 9) ~/ 2],
                value: _pain,
                max: 9,
                tickCount: 10,
                cardColor: AppColors.levelCardSurface,
                borderColor: AppColors.lavender200,
                iconAsset: _painIcons[_pain.round().clamp(0, 9) ~/ 2],
                iconWidth: 20,
                iconHeight: 20,
                badgeWidth: 28,
                badgeHeight: 26,
                badgeTop: 24,
                titleLeft: 14,
                titleTop: 10,
                pillTop: 10,
                sliderLeft: 20,
                sliderTop: 50,
                onChanged: (double v) => setState(() => _pain = v),
              ),
            ],
          ),
        ),
        bottom: LavenderButton(
          label: l10n.continueLabel,
          onPressed: () => context.push(AppRoutes.questionOne),
        ),
        footer: Text(
          l10n.periodPainNote,
          textAlign: TextAlign.center,
          style: AppTypography.subtitle14.copyWith(
            fontFamily: AppTypography.poppins,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 21 / 14,
            letterSpacing: 0,
            color: AppColors.black,
          ),
        ),
      ),
    );
  }
}

class _DateRangeCard extends StatelessWidget {
  const _DateRangeCard({
    required this.cardKey,
    required this.height,
    required this.semanticsLabel,
    required this.startText,
    required this.endText,
    required this.onTap,
  });

  static const BorderRadius _radius = BorderRadius.vertical(
    top: Radius.elliptical(21.157266, 24.450363),
  );

  final Key cardKey;
  final double height;
  final String semanticsLabel;
  final String startText;
  final String endText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle style = AppTypography.subtitle14.copyWith(
      fontFamily: AppTypography.poppins,
      fontSize: 15,
      height: 1.5,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
      color: AppColors.dateValueHint,
    );
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticsLabel,
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Material(
          color: AppColors.levelCardSurface,
          shape: const RoundedRectangleBorder(
            borderRadius: _radius,
            side: BorderSide(color: AppColors.lavender200),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: cardKey,
            onTap: onTap,
            borderRadius: _radius,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double sx = constraints.maxWidth / 350;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      left: 18 * sx,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/images/figma_period_calendar.svg',
                          width: 21,
                          height: 24,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 61 * sx,
                      top: 0,
                      bottom: 0,
                      width: 85 * sx,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            startText.isEmpty ? l10n.startDate : startText,
                            maxLines: 1,
                            style: style,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 150 * sx,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          width: 28 * sx,
                          height: 1,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 200 * sx,
                      top: 0,
                      bottom: 0,
                      width: 85 * sx,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            endText.isEmpty ? l10n.endDate : endText,
                            maxLines: 1,
                            style: style,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 308 * sx,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/images/figma_period_arrow_down.svg',
                          width: 25,
                          height: 26,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.cardKey,
    required this.pillKey,
    required this.badgeKey,
    required this.title,
    required this.titleColor,
    required this.valueLabel,
    required this.value,
    required this.max,
    required this.tickCount,
    required this.cardColor,
    required this.borderColor,
    required this.iconAsset,
    required this.iconWidth,
    required this.iconHeight,
    required this.badgeWidth,
    required this.badgeHeight,
    required this.badgeTop,
    required this.titleLeft,
    required this.titleTop,
    required this.pillTop,
    required this.sliderLeft,
    required this.sliderTop,
    required this.onChanged,
  });

  final Key cardKey;
  final Key pillKey;
  final Key badgeKey;
  final String title;
  final Color titleColor;
  final String valueLabel;
  final double value;
  final double max;
  final int tickCount;
  final Color cardColor;
  final Color borderColor;
  final String iconAsset;
  final double iconWidth;
  final double iconHeight;
  final double badgeWidth;
  final double badgeHeight;
  final double badgeTop;
  final double titleLeft;
  final double titleTop;
  final double pillTop;
  final double sliderLeft;
  final double sliderTop;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: cardKey,
      width: double.infinity,
      height: 94,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double sx = constraints.maxWidth / 350;
          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(20)),
                    border: Border.all(color: borderColor),
                  ),
                ),
              ),
              Positioned(
                left: titleLeft * sx,
                top: titleTop,
                child: Text(
                  title,
                  style: AppTypography.fieldLabel16.copyWith(
                    fontFamily: AppTypography.poppins,
                    fontSize: 16,
                    height: 1.5,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w500,
                    color: titleColor,
                  ),
                ),
              ),
              Positioned(
                right: 10 * sx,
                top: pillTop,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 74),
                      child: Container(
                        key: pillKey,
                        height: 19,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                              color: AppColors.lavender200, width: 0.5),
                        ),
                        child: AnimatedSize(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOut,
                          alignment: Alignment.center,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeInOut,
                            switchOutCurve: Curves.easeInOut,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                              final Animation<Offset> slide = Tween<Offset>(
                                begin: const Offset(0, 0.25),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: slide,
                                  child: child,
                                ),
                              );
                            },
                            child: Text(
                              valueLabel,
                              key: ValueKey<String>(valueLabel),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              style: AppTypography.subtitle14.copyWith(
                                fontFamily: AppTypography.poppins,
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                fontStyle: FontStyle.italic,
                                height: 18 / 12,
                                letterSpacing: 0,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: badgeTop,
                child: Center(
                  child: Container(
                    key: badgeKey,
                    width: badgeWidth,
                    height: badgeHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(5),
                      border:
                          Border.all(color: AppColors.lavender200, width: 0.5),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                        final Animation<double> scale = Tween<double>(
                          begin: 0.85,
                          end: 1.0,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: scale,
                            child: child,
                          ),
                        );
                      },
                      child: SvgPicture.asset(
                        iconAsset,
                        key: ValueKey<String>(iconAsset),
                        width: iconWidth,
                        height: iconHeight,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: sliderLeft * sx,
                top: sliderTop,
                width: 304 * sx,
                child: LevelSlider(
                  value: value,
                  max: max,
                  tickCount: tickCount,
                  semanticLabel: title,
                  onChanged: onChanged,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
