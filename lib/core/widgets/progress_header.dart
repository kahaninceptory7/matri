import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';
import '../theme/app_typography.dart';

/// Back arrow + 8 high progress track + `n/8` counter (Figma `Frame 179`).
class ProgressHeader extends StatelessWidget {
  const ProgressHeader({
    required this.step,
    required this.totalSteps,
    required this.onBack,
    required this.backSemanticsLabel,
    super.key,
  });

  final int step;
  final int totalSteps;
  final VoidCallback onBack;
  final String backSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    final double value = (step / totalSteps).clamp(0.0, 1.0);

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Semantics(
            button: true,
            label: backSemanticsLabel,
            child: SizedBox(
              width: 48,
              height: 48,
              child: IconButton(
                onPressed: onBack,
                padding: EdgeInsets.zero,
                iconSize: 20,
                alignment: Alignment.centerLeft,
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  size: 20,
                  color: AppColors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: ClipRRect(
              borderRadius: AppRadii.lgAll,
              child: SizedBox(
                height: 8,
                child: LinearProgressIndicator(
                  value: value,
                  backgroundColor: AppColors.lavender100,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.lavender200,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 28,
            child: Text(
              '$step/$totalSteps',
              textAlign: TextAlign.right,
              style: AppTypography.progressLabel,
            ),
          ),
        ],
      ),
    );
  }
}
