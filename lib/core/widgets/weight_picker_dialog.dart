import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Shows a rounded cylindrical wheel dialog for picking weight in lb or kg.
///
/// Returns a formatted string like `'132.2 lb'` or `'60 kg'` (omitting `.0`
/// when the decimal digit is zero), or `null` when cancelled.
Future<String?> showMatriWeightPicker({
  required BuildContext context,
  String initialWeight = '',
  String title = 'Select Weight',
  String confirmText = 'OK',
  String cancelText = 'Cancel',
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => MatriWeightPickerDialog(
      initialWeight: initialWeight,
      title: title,
      confirmText: confirmText,
      cancelText: cancelText,
    ),
  );
}

class MatriWeightPickerDialog extends StatefulWidget {
  const MatriWeightPickerDialog({
    this.initialWeight = '',
    this.title = 'Select Weight',
    this.confirmText = 'OK',
    this.cancelText = 'Cancel',
    super.key,
  });

  final String initialWeight;
  final String title;
  final String confirmText;
  final String cancelText;

  static const int minLb = 40;
  static const int maxLb = 500;
  static const int minKg = 20;
  static const int maxKg = 250;

  @override
  State<MatriWeightPickerDialog> createState() =>
      _MatriWeightPickerDialogState();
}

class _MatriWeightPickerDialogState extends State<MatriWeightPickerDialog> {
  static final RegExp _weightPattern =
      RegExp(r'^(\d+)(?:\.(\d))?\s*(lb|kg)$');
  static const double _kgPerLb = 0.45359237;
  static const double _itemExtent = 40;
  static const double _wheelHeight = 232;

  late bool _isKg;
  late int _whole;
  late int _decimal;

  late FixedExtentScrollController _wholeController;
  late FixedExtentScrollController _decimalController;
  late FixedExtentScrollController _unitController;

  int get _minWhole => _isKg
      ? MatriWeightPickerDialog.minKg
      : MatriWeightPickerDialog.minLb;
  int get _maxWhole => _isKg
      ? MatriWeightPickerDialog.maxKg
      : MatriWeightPickerDialog.maxLb;

  @override
  void initState() {
    super.initState();
    _isKg = false;
    _whole = 132;
    _decimal = 2;

    final String raw = widget.initialWeight.trim().toLowerCase();
    final RegExpMatch? match = _weightPattern.firstMatch(raw);
    if (match != null) {
      _isKg = match.group(3) == 'kg';
      _whole = int.parse(match.group(1)!).clamp(_minWhole, _maxWhole);
      _decimal = match.group(2) != null ? int.parse(match.group(2)!) : 0;
    }

    _wholeController = FixedExtentScrollController(
      initialItem: _whole - _minWhole,
    );
    _decimalController = FixedExtentScrollController(initialItem: _decimal);
    _unitController = FixedExtentScrollController(initialItem: _isKg ? 1 : 0);
  }

  @override
  void dispose() {
    _wholeController.dispose();
    _decimalController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  static ({int whole, int decimal}) _convert({
    required int whole,
    required int decimal,
    required bool toKg,
  }) {
    final double value = whole + decimal / 10.0;
    final double converted = toKg ? value * _kgPerLb : value / _kgPerLb;
    final int min =
        toKg ? MatriWeightPickerDialog.minKg : MatriWeightPickerDialog.minLb;
    final int max =
        toKg ? MatriWeightPickerDialog.maxKg : MatriWeightPickerDialog.maxLb;
    final int tenths = (converted * 10).round().clamp(min * 10, max * 10);
    return (whole: tenths ~/ 10, decimal: tenths % 10);
  }

  void _onUnitChanged(int index) {
    final bool nextIsKg = index == 1;
    if (nextIsKg == _isKg) return;
    setState(() {
      final ({int whole, int decimal}) next = _convert(
        whole: _whole,
        decimal: _decimal,
        toKg: nextIsKg,
      );
      _isKg = nextIsKg;
      _whole = next.whole;
      _decimal = next.decimal;
      _wholeController.dispose();
      _decimalController.dispose();
      _wholeController = FixedExtentScrollController(
        initialItem: _whole - _minWhole,
      );
      _decimalController = FixedExtentScrollController(initialItem: _decimal);
    });
  }

  String _formattedValue() {
    final String unit = _isKg ? 'kg' : 'lb';
    if (_decimal == 0) return '$_whole $unit';
    return '$_whole.$_decimal $unit';
  }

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
                        Expanded(
                          child: KeyedSubtree(
                            key: ValueKey<bool>(_isKg),
                            child: _buildWheel(
                              wheelKey: const Key('weight-whole-wheel'),
                              controller: _wholeController,
                              itemCount: _maxWhole - _minWhole + 1,
                              selectedIndex: _whole - _minWhole,
                              labelFor: (int i) => '${_minWhole + i}',
                              onSelectedItemChanged: (int i) {
                                setState(() {
                                  _whole = _minWhole + i;
                                });
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: KeyedSubtree(
                            key: ValueKey<bool>(_isKg),
                            child: _buildWheel(
                              wheelKey: const Key('weight-decimal-wheel'),
                              controller: _decimalController,
                              itemCount: 10,
                              selectedIndex: _decimal,
                              labelFor: (int i) => '$i',
                              onSelectedItemChanged: (int i) {
                                setState(() {
                                  _decimal = i;
                                });
                              },
                            ),
                          ),
                        ),
                        Expanded(
                          child: _buildWheel(
                            wheelKey: const Key('weight-unit-wheel'),
                            controller: _unitController,
                            itemCount: 2,
                            selectedIndex: _isKg ? 1 : 0,
                            labelFor: (int i) => i == 0 ? 'lb' : 'kg',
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
