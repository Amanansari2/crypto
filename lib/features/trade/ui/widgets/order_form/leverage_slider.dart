// import 'package:flutter/material.dart';
//
// class LeverageSlider extends StatelessWidget {
//   final int value;
//   final ValueChanged<int> onChanged;
//
//   const LeverageSlider({
//     super.key,
//     required this.value,
//     required this.onChanged,
//   });
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         return GestureDetector(
//           behavior: HitTestBehavior.opaque,
//
//           onTapDown: (details) {
//             final width = constraints.maxWidth;
//
//             final dx =
//             details.localPosition.dx.clamp(
//               0.0,
//               width,
//             );
//
//             final leverage = ((dx / width) * 149 + 1)
//                 .round();
//
//             onChanged(leverage);
//           },
//
//           onHorizontalDragUpdate: (details) {
//             final width = constraints.maxWidth;
//
//             final dx =
//             details.localPosition.dx.clamp(
//               0.0,
//               width,
//             );
//
//             final leverage = ((dx / width) * 149 + 1)
//                 .round();
//
//             onChanged(leverage);
//           },
//
//           child: SizedBox(
//             height: 55,
//             child: CustomPaint(
//               size: Size(
//                 constraints.maxWidth,
//                 55,
//               ),
//               painter: LeverageSliderPainter(
//                 leverage: value,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
// }
//
// class LeverageSliderPainter extends CustomPainter {
//   final int leverage;
//
//   LeverageSliderPainter({
//     required this.leverage,
//   });
//
//   static const List<int> points = [
//     1,
//     30,
//     60,
//     90,
//     120,
//     150,
//   ];
//
//   @override
//   void paint(
//       Canvas canvas,
//       Size size,
//       ) {
//     const trackY = 12.0;
//
//     final inactivePaint = Paint()
//       ..color = Colors.grey.shade400
//       ..strokeWidth = 2;
//
//     final activePaint = Paint()
//       ..color = Colors.blue
//       ..strokeWidth = 2;
//
//     final progress =
//         (leverage - 1) / (150 - 1);
//
//     final thumbX =
//         progress * size.width;
//
//     /// Track
//     canvas.drawLine(
//       Offset(0, trackY),
//       Offset(size.width, trackY),
//       inactivePaint,
//     );
//
//     /// Active Track
//     canvas.drawLine(
//       Offset(0, trackY),
//       Offset(thumbX, trackY),
//       activePaint,
//     );
//
//     /// Markers
//     for (final point in points) {
//       final p =
//           (point - 1) / (150 - 1);
//
//       final x = p * size.width;
//
//       final selected =
//           leverage >= point;
//
//       final rect = Rect.fromCenter(
//         center: Offset(x, trackY),
//         width: 7,
//         height: 7,
//       );
//
//       canvas.drawRect(
//         rect,
//         Paint()
//           ..color = selected
//               ? Colors.blue
//               : Colors.white,
//       );
//
//       canvas.drawRect(
//         rect,
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 1.2
//           ..color = Colors.blue,
//       );
//
//       final tp = TextPainter(
//         text: TextSpan(
//           text: '${point}X',
//           style: const TextStyle(
//             fontSize: 12,
//             color: Colors.grey,
//           ),
//         ),
//         textDirection:
//         TextDirection.ltr,
//       );
//
//       tp.layout();
//
//       tp.paint(
//         canvas,
//         Offset(
//           x - tp.width / 2,
//           32,
//         ),
//       );
//     }
//
//     /// Thumb
//     canvas.drawCircle(
//       Offset(thumbX, trackY),
//       6,
//       Paint()..color = Colors.blue,
//     );
//
//     canvas.drawCircle(
//       Offset(thumbX, trackY),
//       3,
//       Paint()..color = Colors.white,
//     );
//   }
//
//   @override
//   bool shouldRepaint(
//       covariant LeverageSliderPainter oldDelegate,
//       ) {
//     return leverage !=
//         oldDelegate.leverage;
//   }
// }




import 'package:flutter/material.dart';

class LeverageSlider extends StatelessWidget {
  final int value;
  final int maxLeverage;
  final ValueChanged<int> onChanged;

  const LeverageSlider({
    super.key,
    required this.value,
    required this.maxLeverage,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final max = maxLeverage < 1 ? 1 : maxLeverage;
    final safeValue = value.clamp(1, max);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        int calculateLeverage(double dx) {
          if (max <= 1 || width <= 0) return 1;

          final position = dx.clamp(0.0, width);
          return ((position / width) * (max - 1) + 1).round();
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            onChanged(calculateLeverage(details.localPosition.dx));
          },
          onHorizontalDragUpdate: (details) {
            onChanged(calculateLeverage(details.localPosition.dx));
          },
          child: SizedBox(
            height: 55,
            child: CustomPaint(
              size: Size(width, 55),
              painter: LeverageSliderPainter(
                leverage: safeValue,
                maxLeverage: max,
              ),
            ),
          ),
        );
      },
    );
  }
}

class LeverageSliderPainter extends CustomPainter {
  final int leverage;
  final int maxLeverage;

  LeverageSliderPainter({
    required this.leverage,
    required this.maxLeverage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const trackY = 12.0;

    final max = maxLeverage < 1 ? 1 : maxLeverage;
    final safeValue = leverage.clamp(1, max);

    final inactivePaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 2;

    final activePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2;

    final progress = max <= 1
        ? 0.0
        : (safeValue - 1) / (max - 1);

    final thumbX = progress * size.width;

    canvas.drawLine(
      Offset(0, trackY),
      Offset(size.width, trackY),
      inactivePaint,
    );

    canvas.drawLine(
      Offset(0, trackY),
      Offset(thumbX, trackY),
      activePaint,
    );

    // final points = <int>{
    //   1,
    //   30,
    //   60,
    //   90,
    //   120,
    //   max,
    // }.where((point) => point <= max).toList()
    //   ..sort();

    final points = List<int>.generate(6, (index) {
      if (index == 0) return 1;
      return ((max * index) / 5).round();
    }).toSet().toList()
      ..sort();

    for (final point in points) {
      final p = max <= 1 ? 0.0 : (point - 1) / (max - 1);
      final x = p * size.width;

      final selected = safeValue >= point;

      final rect = Rect.fromCenter(
        center: Offset(x, trackY),
        width: 7,
        height: 7,
      );

      canvas.drawRect(
        rect,
        Paint()
          ..color = selected ? Colors.blue : Colors.white,
      );

      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.blue,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${point}X',
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      tp.layout();

      // tp.paint(
      //   canvas,
      //   Offset(x - tp.width / 2, 32),
      // );

      double labelX = x - tp.width / 2;

// First label ko left edge ke andar rakho
      if (labelX < 0) {
        labelX = 0;
      }

// Last label ko right edge ke andar rakho
      if (labelX + tp.width > size.width) {
        labelX = size.width - tp.width;
      }

      tp.paint(
        canvas,
        Offset(labelX, 32),
      );
    }

    canvas.drawCircle(
      Offset(thumbX, trackY),
      6,
      Paint()..color = Colors.blue,
    );

    canvas.drawCircle(
      Offset(thumbX, trackY),
      3,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant LeverageSliderPainter oldDelegate) {
    return leverage != oldDelegate.leverage ||
        maxLeverage != oldDelegate.maxLeverage;
  }
}
