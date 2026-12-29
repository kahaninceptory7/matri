import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Shows a rounded cylindrical wheel dialog for picking height in ft/in or cm.
///
/// Returns a formatted string like `'5 ft 2 in'` or `'157 cm'`, or `null` when
/// cancelled.
Future<String?> showMatriHeightPicker({
  required BuildContext context,
  String initialHeight = '',
  String title = 'Select Height',
  String confirmText = 'OK',
  String cancelText = 'Cancel',
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => MatriHeightPickerDialog(
      initialHeight: initialHeight,
      title: title,
      confirmText: confirmText,
      cancelText: cancelText,
    ),
  );
}

class MatriHeightPickerDialog extends StatefulWidget {
  const MatriHeightPickerDialog({
    this.initialHeight = '',
    this.title = 'Select Height',
    this.confirmText = 'OK',
    this.cancelText = 'Cancel',
    super.key,
  });

  final String initialHeight;
  final String title;
  final String confirmText;
  final String cancelText;

  static const int minFeet = 3;
  static const int maxFeet = 8;
  static const int minInches = 0;
  static const int maxInches = 11;
  static const int minCm = 90;
  static const int maxCm = 250;

  @override
  State<MatriHeightPickerDialog> createState() =>
      _MatriHeightPickerDialogState();
}

class _MatriHeightPickerDialogState extends State<MatriHeightPickerDialog> {
  static final RegExp _ftInPattern = RegExp(r'^(\d+)\s*ft\s*(\d+)\s*in$');
  static final RegExp _cmPattern = RegExp(r'^(\d+)\s*cm$');

  static const double _itemExtent = 40;
  static const double _wheelHeight = 232;

  late bool _isCm;
  late int _feet;
  late int _inches;
  late int _cm;

  late FixedExtentScrollController _feetController;
  late FixedExtentScrollController _inchesController;
  late FixedExtentScrollController _cmController;
  late FixedExtentScrollController _unitController;

  @override
  void initState() {
    super.initState();
    _isCm = false;
    _feet = 5;
    _inches = 2;
    _cm = _toCm(_feet, _inches);

    final String raw = widget.initialHeight.trim().toLowerCase();
    final RegExpMatch? cmMatch = _cmPattern.firstMatch(raw);
    final RegExpMatch? ftInMatch = _ftInPattern.firstMatch(raw);
    if (cmMatch != null) {
      _isCm = true;
      _cm = int.parse(cmMatch.group(1)!)
          .clamp(MatriHeightPickerDialog.minCm, MatriHeightPickerDialog.maxCm);
      final ({int feet, int inches}) ftIn = _toFtIn(_cm);
      _feet = ftIn.feet;
      _inches = ftIn.inches;
    } else if (ftInMatch != null) {
      _feet = int.parse(ftInMatch.group(1)!).clamp(
          MatriHeightPickerDialog.minFeet, MatriHeightPickerDialog.maxFeet);
      _inches = int.parse(ftInMatch.group(2)!).clamp(
          MatriHeightPickerDialog.minInches, MatriHeightPickerDialog.maxInches);
      _cm = _toCm(_feet, _inches);
    }

    _feetController = FixedExtentScrollController(
      initialItem: _feet - MatriHeightPickerDialog.minFeet,
    );
    _inchesController = FixedExtentScrollController(
      initialItem: _inches - MatriHeightPickerDialog.minInches,
    );
    _cmController = FixedExtentScrollController(
      initialItem: _cm - MatriHeightPickerDialog.minCm,
    );
    _unitController = FixedExtentScrollController(initialItem: _isCm ? 1 : 0);
  }

  @override
  void dispose() {
    _feetController.dispose();
    _inchesController.dispose();
    _cmController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  static int _toCm(int feet, int inches) => ((feet * 12 + inches) * 2.54)
      .round()
      .clamp(MatriHeightPickerDialog.minCm, MatriHeightPickerDialog.maxCm);

  static ({int feet, int inches}) _toFtIn(int cm) {
    const int minTotal =
        MatriHeightPickerDialog.minFeet * 12 + MatriHeightPickerDialog.minInches;
    const int maxTotal =
        MatriHeightPickerDialog.maxFeet * 12 + MatriHeightPickerDialog.maxInches;
    final int total = (cm / 2.54).round().clamp(minTotal, maxTotal);
    return (feet: total ~/ 12, inches: total % 12);
  }

  void _onUnitChanged(int index) {
    final bool nextIsCm = index == 1;
    if (nextIsCm == _isCm) return;
    setState(() {
      if (nextIsCm) {
        _cm = _toCm(_feet, _inches);
        _cmController.dispose();
        _cmController = FixedExtentScrollController(
          initialItem: _cm - MatriHeightPickerDialog.minCm,
        );
      } else {
        final ({int feet, int inches}) ftIn = _toFtIn(_cm);
        _feet = ftIn.feet;
        _inches = ftIn.inches;
        _feetController.dispose();
        _inchesController.dispose();
        _feetController = FixedExtentScrollController(
          initialItem: _feet - MatriHeightPickerDialog.minFeet,
        );
        _inchesController = FixedExtentScrollController(
          initialItem: _inches - MatriHeightPickerDialog.minInches,
        );
      }
      _isCm = nextIsCm;
    });
  }

  String _formattedValue() => _isCm ? '$_cm cm' : '$_feet ft $_inches in';

  Widget _buildWheel({
    required Key wheelKey,
    required FixedExtentScrollController controller,
    required int itemCount,
    required int selectedIndex,
    required String Function(int index) labelFor,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return ListWheelScrollView.useDelegate(
      key: wheelKey,
      controller: controller,
      itemExtent: _itemExtent,
      diameterRatio: 1.5,
      perspective: 0.004,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: onSelectedItemChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: itemCount,
        builder: (BuildContext context, int index) {
          final int distance = (index - selectedIndex).abs();
          final double fontSize = switch (distance) {
            0 => 22,
            1 => 20,
            2 => 16,
            _ => 13,
          };
          final double opacity = switch (distance) {
            0 => 1.0,
            1 => 0.85,
            2 => 0.55,
            _ => 0.35,
          };
          return Center(
            child: Opacity(
              opacity: opacity,
              child: Text(
                labelFor(index),
                maxLines: 1,
                style: AppTypography.fieldLabel16.copyWith(
                  fontFamily: AppTypography.poppins,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w400,
                  color: AppColors.black,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: AppTypography.heading18.copyWith(
                  fontFamily: AppTypography.poppins,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: _wheelHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Soft lavender pill highlight across the active center row.
                    Container(
                      height: _itemExtent + 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE3F7),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFE0D2F2),
                          width: 1,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        if (_isCm) ...[
                          Expanded(
                            flex: 2,
                            child: _buildWheel(
                              wheelKey: const Key('height-cm-wheel'),
                              controller: _cmController,
                              itemCount: MatriHeightPickerDialog.maxCm -
                                  MatriHeightPickerDialog.minCm +
                                  1,
                              selectedIndex: _cm - MatriHeightPickerDialog.minCm,
                              labelFor: (int i) =>
                                  '${MatriHeightPickerDialog.minCm + i}',
                              onSelectedItemChanged: (int i) {
                                setState(() {
                                  _cm = MatriHeightPickerDialog.minCm + i;
                                });
                              },
                            ),
                          ),
                        ] else ...[
                          Expanded(
                            child: _buildWheel(
                              wheelKey: const Key('height-feet-wheel'),
                              controller: _feetController,
                              itemCount: MatriHeightPickerDialog.maxFeet -
                                  MatriHeightPickerDialog.minFeet +
                                  1,
                              selectedIndex:
                                  _feet - MatriHeightPickerDialog.minFeet,
                              labelFor: (int i) =>
                                  '${MatriHeightPickerDialog.minFeet + i}',
                              onSelectedItemChanged: (int i) {
                                setState(() {
                                  _feet = MatriHeightPickerDialog.minFeet + i;
                                });
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              'ft',
                              style: AppTypography.fieldLabel16.copyWith(
                                fontFamily: AppTypography.poppins,
                                fontSize: 22,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _buildWheel(
                              wheelKey: const Key('height-inches-wheel'),
                              controller: _inchesController,
                              itemCount: MatriHeightPickerDialog.maxInches -
                                  MatriHeightPickerDialog.minInches +
                                  1,
                              selectedIndex:
                                  _inches - MatriHeightPickerDialog.minInches,
                              labelFor: (int i) =>
                                  '${MatriHeightPickerDialog.minInches + i}',
                              onSelectedItemChanged: (int i) {
                                setState(() {
                                  _inches =
                                      MatriHeightPickerDialog.minInches + i;
                                });
                              },
                            ),
                          ),
                        ],
                        Expanded(
                          child: _buildWheel(
                            wheelKey: const Key('height-unit-wheel'),
                            controller: _unitController,
                            itemCount: 2,
                            selectedIndex: _isCm ? 1 : 0,
                            labelFor: (int i) => i == 0 ? 'In' : 'cm',
                            onSelectedItemChanged: _onUnitChanged,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      widget.cancelText,
                      style: const TextStyle(color: AppColors.brand),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_formattedValue()),
                    child: Text(
                      widget.confirmText,
                      style: const TextStyle(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
