
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_sliders/sliders.dart';

class CustomTradeSlider extends StatelessWidget {
  const CustomTradeSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.divisions = 5,
    this.activeColor = Colors.blue,
    this.inactiveColor = const Color(0xFFBDBDBD),
    this.showLabels = true,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final Color activeColor;
  final Color inactiveColor;
  final bool showLabels;
  final int divisions;

  double get interval => (max - min) / divisions;

  @override
  Widget build(BuildContext context) {
    final safeValue = value.clamp(min, max).toDouble();

    return SfSliderTheme(
      data: SfSliderThemeData(
        activeTrackHeight: 4,
        inactiveTrackHeight: 4,
        trackCornerRadius: 4,
        thumbRadius: 9,
        overlayRadius: 16,
        activeTrackColor: activeColor,
        inactiveTrackColor: inactiveColor.withOpacity(0.35),
        thumbColor: activeColor,
        overlayColor: activeColor.withOpacity(0.12),
        activeDividerColor: activeColor,
        inactiveDividerColor: inactiveColor,
        tooltipBackgroundColor: activeColor,
        tooltipTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: SfSlider(
        edgeLabelPlacement: EdgeLabelPlacement.inside,
        min: min,
        max: max,
        value: safeValue,
        interval: interval,
        minorTicksPerInterval: 0,
        showTicks: false,
        showDividers: true,
        showLabels: showLabels,
        enableTooltip: false,
        labelFormatterCallback: (dynamic actualValue, String formattedText) {
          final number = (actualValue as num).toDouble();
          return '${number.toStringAsFixed(0)}%';
        },
        dividerShape: const _DiamondDividerShape(),
        activeColor: activeColor,
        inactiveColor: inactiveColor,
        onChanged: (dynamic newValue) {
          onChanged((newValue as num).toDouble());
        },
      ),
    );
  }
}

class _DiamondDividerShape extends SfDividerShape {
  const _DiamondDividerShape();

  @override
  Size getPreferredSize(
      SfSliderThemeData themeData, {
        bool? isActive,
      }) {
    return const Size(10, 10);
  }

  @override
  void paint(
      PaintingContext context,
      Offset center,
      Offset? thumbCenter,
      Offset? startThumbCenter,
      Offset? endThumbCenter, {
        required RenderBox parentBox,
        required SfSliderThemeData themeData,
        SfRangeValues? currentValues,
        dynamic currentValue,
        required Paint? paint,
        required Animation<double> enableAnimation,
        required TextDirection textDirection,
      }) {

    final isActive = thumbCenter != null &&
        (textDirection == TextDirection.ltr
            ? center.dx <= thumbCenter.dx
            : center.dx >= thumbCenter.dx);




    final diamondPaint = Paint()
      ..color = isActive
          ? (themeData.activeDividerColor ?? Colors.blue)
          : (themeData.inactiveDividerColor ?? Colors.grey)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    const edgeOffset = 5.0;

    Offset diamondCenter = center;

    if (center.dx <= parentBox.size.width * 0.15) {
      // First diamond: move to exact track starting corner.
      diamondCenter = center.translate(-edgeOffset, 0);
    } else if (center.dx >= parentBox.size.width * 0.85) {
      // Last diamond: move to exact track ending corner.
      diamondCenter = center.translate(edgeOffset, 0);
    }

    const size = 4.0;

    final path = Path()
      ..moveTo(diamondCenter.dx, diamondCenter.dy - size)
      ..lineTo(diamondCenter.dx + size, diamondCenter.dy)
      ..lineTo(diamondCenter.dx, diamondCenter.dy + size)
      ..lineTo(diamondCenter.dx - size, diamondCenter.dy)
      ..close();

    context.canvas.drawPath(path, diamondPaint);
  }
}
