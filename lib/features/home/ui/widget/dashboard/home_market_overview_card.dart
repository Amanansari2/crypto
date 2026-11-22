import 'package:crypto_app/core/utils/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../trade/data/providers/home_ticker_provider.dart';
import '../../../data/model/feer_greed_model.dart';
import '../../../data/model/market_cap_history_model.dart';
import '../../../data/provider/market_overview_provider.dart';
import 'dart:math' as math;

class HomeMarketOverviewCard extends ConsumerWidget {
  final String marketCap;
  final String marketChange;
  final String btcPrice;
  final String btcChange;
  final String ethPrice;
  final String ethChange;

  const HomeMarketOverviewCard({
    super.key,
    this.marketCap = '\$2.48T',
    this.marketChange = '+2.36%',
    this.btcPrice = '67,420.50',
    this.btcChange = '+2.45%',
    this.ethPrice = '3,520.80',
    this.ethChange = '+1.82%',
  });

  String _formatMarketCap(double? value) {
    if (value == null) return '\$--';

    if (value >= 1e12) {
      return '\$${(value / 1e12).toStringAsFixed(2)} T';
    }

    if (value >= 1e9) {
      return '\$${(value / 1e9).toStringAsFixed(2)} B';
    }

    if (value >= 1e6) {
      return '\$${(value / 1e6).toStringAsFixed(2)} M';
    }

    return '\$${value.toStringAsFixed(2)}';
  }

  String _formatPercentage(double? value) {
    if (value == null) return '--';

    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(2)}%';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.watch(marketOverviewRefreshProvider);
    final globalMarketAsync = ref.watch(globalMarketOverviewProvider);
    final marketHistoryAsync = ref.watch(marketCapHistoryProvider);
    final fearGreedAsync = ref.watch(fearGreedProvider);

    final btcTickerAsync = ref.watch(
      homeTickerProvider('BTCUSDT'),
    );

    final ethTickerAsync = ref.watch(
      homeTickerProvider('ETHUSDT'),
    );

    final btcTicker = btcTickerAsync.value;
    final ethTicker = ethTickerAsync.value;

    final btcPriceText = btcTicker != null
        ? btcTicker.lastPrice.toStringAsFixed(2)
        : btcPrice;

    final btcChangeText = btcTicker != null
        ? _formatPercentage(btcTicker.priceChangePercent)
        : btcChange;

    final ethPriceText = ethTicker != null
        ? ethTicker.lastPrice.toStringAsFixed(2)
        : ethPrice;

    final ethChangeText = ethTicker != null
        ? _formatPercentage(ethTicker.priceChangePercent)
        : ethChange;


    final marketHistory = marketHistoryAsync.when(
      data: (data) => data,
      loading: () => <MarketCapHistoryModel>[],
      error: (_, __) => <MarketCapHistoryModel>[],
    );


    final marketCapText = globalMarketAsync.when(
      data: (data) => _formatMarketCap(data.totalMarketCap),
      loading: () => marketCap,
      error: (_, __) => marketCap,
    );

    final fearGreedData = fearGreedAsync.when(
      data: (data) => data,
      loading: () => null,
      error: (_, __) => null,
    );

    final marketChangeText = globalMarketAsync.when(
      data: (data) => _formatPercentage(data.marketCapChangePercentage24h),
      loading: () => marketChange,
      error: (_, __) => marketChange,
    );

    final background = isDark
        ? const Color(0xFF111D30)
        : const Color(0xFFF0F6FF);

    final cardColor = isDark
        ? const Color(0xFF1A2940)
        : Colors.white;

    final primaryText = isDark
        ? Colors.white
        : const Color(0xFF172B4D);

    final secondaryText = isDark
        ? const Color(0xFFB0BED2)
        : const Color(0xFF647895);

    const blue = Color(0xFF2583F7);

    final marketChangeValue = double.tryParse(
      marketChangeText
          .replaceAll('%', '')
          .replaceAll('+', '')
          .trim(),
    );

    final marketChangeColor = marketChangeValue == null
        ? blue
        : marketChangeValue > 0
        ? AppColors.green
        : marketChangeValue < 0
        ? AppColors.red
        : Colors.grey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: blue.withValues(alpha: isDark ? 0.16 : 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Market Cap',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                marketCapText,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),

              const SizedBox(width: 12),

              Text(
                marketChangeText,
                style:  TextStyle(
                  color: marketChangeColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          SizedBox(
            height: 72,
            width: double.infinity,
            child: CustomPaint(
              painter: _MarketGraphPainter(
                color: blue,
                isDark: isDark,
                marketHistory: marketHistory,
              ),
            ),
          ),

          const SizedBox(height: 12),

          _FearGreedCard(isDark: isDark,  fearGreed: fearGreedData,),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _CoinCard(
                  symbol: 'BTC',
                  price: btcPriceText,
                  change: btcChangeText,
                  icon: Icons.currency_bitcoin,
                  iconColor: const Color(0xFFF7931A),
                  isDark: isDark,
                  cardColor: cardColor,
                  primaryText: primaryText,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _CoinCard(
                  symbol: 'ETH',
                  price: ethPriceText,
                  change: ethChangeText,
                  icon: Icons.diamond_rounded,
                  iconColor: const Color(0xFF627EEA),
                  isDark: isDark,
                  cardColor: cardColor,
                  primaryText: primaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoinCard extends StatelessWidget {
  final String symbol;
  final String price;
  final String change;
  final IconData icon;
  final Color iconColor;
  final bool isDark;
  final Color cardColor;
  final Color primaryText;

  const _CoinCard({
    required this.symbol,
    required this.price,
    required this.change,
    required this.icon,
    required this.iconColor,
    required this.isDark,
    required this.cardColor,
    required this.primaryText,
  });

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2583F7);

    final changeValue = double.tryParse(
      change.replaceAll('%', '').replaceAll('+', '').trim(),
    );

    final changeColor = changeValue == null
        ? blue
        : changeValue > 0
        ? AppColors.green
        : changeValue < 0
        ? AppColors.red
        : Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: blue.withValues(alpha: 0.10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 5),
              Text(
                symbol,
                style: TextStyle(
                  color: primaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              price,
              style: TextStyle(
                color: primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(height: 3),

          Text(
            change,
            style:  TextStyle(
              color: changeColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketGraphPainter extends CustomPainter {
  final Color color;
  final bool isDark;
  final List<MarketCapHistoryModel> marketHistory;

  _MarketGraphPainter({
    required this.color,
    required this.isDark,
    required this.marketHistory
  });

  @override

  @override
  void paint(Canvas canvas, Size size) {
    // API history se graph points
    final values = marketHistory
        .map((item) => item.totalMarketCap)
        .toList();

    // API data available na ho to existing graph preserve rahega
    final List<Offset> points;

    if (values.length < 2) {
      points = [
        const Offset(0.00, 0.77),
        const Offset(0.08, 0.75),
        const Offset(0.15, 0.61),
        const Offset(0.23, 0.66),
        const Offset(0.31, 0.48),
        const Offset(0.40, 0.57),
        const Offset(0.48, 0.67),
        const Offset(0.56, 0.64),
        const Offset(0.65, 0.49),
        const Offset(0.73, 0.34),
        const Offset(0.82, 0.40),
        const Offset(0.91, 0.20),
        const Offset(1.00, 0.08),
      ];
    } else {
      final minValue = values.reduce((a, b) => a < b ? a : b);
      final maxValue = values.reduce((a, b) => a > b ? a : b);
      final range = maxValue - minValue;

      points = List.generate(values.length, (index) {
        final x = index / (values.length - 1);

        final normalized = range == 0
            ? 0.5
            : (values[index] - minValue) / range;

        final y = 0.77 - (normalized * 0.69);

        return Offset(x, y);
      });
    }

    final path = Path();

    for (int i = 0; i < points.length; i++) {
      final point = Offset(
        points[i].dx * size.width,
        points[i].dy * size.height,
      );

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        final previous = Offset(
          points[i - 1].dx * size.width,
          points[i - 1].dy * size.height,
        );

        final midX = (previous.dx + point.dx) / 2;

        path.cubicTo(
          midX,
          previous.dy,
          midX,
          point.dy,
          point.dx,
          point.dy,
        );
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: isDark ? 0.24 : 0.18),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);
  }


  @override
  bool shouldRepaint(covariant _MarketGraphPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.isDark != isDark ||
        oldDelegate.marketHistory != marketHistory;
  }
}



class _FearGreedCard extends StatelessWidget {
  final bool isDark;
  final FearGreedModel? fearGreed;

  const _FearGreedCard({
    required this.isDark,
    required this.fearGreed,
  });

  Color _sentimentColor(int score) {
    if (score <= 24) return  AppColors.red;
    if (score <= 44) return  Colors.deepOrange;
    if (score <= 54) return  Colors.yellowAccent;
    if (score <= 74) return  AppColors.green;
    return Colors.lightGreen;
  }

  @override
  Widget build(BuildContext context) {
    final score = (fearGreed?.current?.value ?? 0).clamp(0, 100);
    final progress = score / 100;

    final classification =
        fearGreed?.current?.classification ?? '--';

    final yesterdayScore = fearGreed?.yesterday?.value;
    final lastWeekScore = fearGreed?.lastWeek?.value;

    final sentimentColor = _sentimentColor(score);

    final primaryText = isDark
        ? Colors.white
        : const Color(0xFF172B4D);

    final secondaryText = isDark
        ? const Color(0xFFB0BED2)
        : const Color(0xFF647895);

    final background = isDark
        ? const Color(0xFF111D32)
        : const Color(0xFFFFFFFF);

    final panelBackground = isDark
        ? const Color(0xFF1C2B48)
        : const Color(0xFFF3F6FC);

    final borderColor = isDark
        ? const Color(0xFF405783).withValues(alpha: 0.65)
        : const Color(0xFFDCE5F3);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? const Color(0xFF000000).withValues(alpha: 0.15)
                : const Color(0xFF647FA8).withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Fear & Greed Index',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 7),
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: secondaryText,
              ),
            ],
          ),

          const SizedBox(height: 2),

          SizedBox(
            width: double.infinity,
            height: 178,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(double.infinity, 178),
                  painter: _FearGreedGaugePainter(
                    score: score,
                    isDark: isDark,
                    textColor: secondaryText,
                  ),
                ),

                Positioned(
                  top: 76,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '$score',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 37,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.5,
                                shadows: [
                                  Shadow(
                                    color: sentimentColor.withValues(
                                      alpha: isDark ? 0.35 : 0.18,
                                    ),
                                    blurRadius: 22,
                                  ),
                                ],
                              ),
                            ),
                            TextSpan(
                              text: ' / 100',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: sentimentColor.withValues(
                            alpha: isDark ? 0.16 : 0.10,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: sentimentColor.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Text(
                          classification,
                          style: TextStyle(
                            color: sentimentColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 3),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: panelBackground,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: borderColor.withValues(alpha: 0.8),
              ),
              gradient: LinearGradient(
                colors: isDark
                    ? [
                  const Color(0xFF26395D),
                  const Color(0xFF1A2944),
                ]
                    : [
                  const Color(0xFFF7F9FF),
                  const Color(0xFFEDF2FB),
                ],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _FearGreedHistoryValue(
                    title: 'Yesterday',
                    value: yesterdayScore,
                    isDark: isDark,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                ),
                Container(
                  width: 1,
                  height: 38,
                  color: borderColor,
                ),
                Expanded(
                  child: _FearGreedHistoryValue(
                    title: 'Last Week',
                    value: lastWeekScore,
                    isDark: isDark,
                    primaryText: primaryText,
                    secondaryText: secondaryText,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: isDark
                  ? const Color(0xFF293B5D)
                  : const Color(0xFFE5EAF3),
              valueColor: AlwaysStoppedAnimation(sentimentColor),
            ),
          ),

          const SizedBox(height: 7),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Extreme Fear',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Extreme Greed',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FearGreedHistoryValue extends StatelessWidget {
  final String title;
  final int? value;
  final bool isDark;
  final Color primaryText;
  final Color secondaryText;

  const _FearGreedHistoryValue({
    required this.title,
    required this.value,
    required this.isDark,
    required this.primaryText,
    required this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.calendar_month_rounded,
          size: 19,
          color: secondaryText,
        ),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: secondaryText,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value?.toString() ?? '--',
              style: TextStyle(
                color: primaryText,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FearGreedGaugePainter extends CustomPainter {
  final int score;
  final bool isDark;
  final Color textColor;

  _FearGreedGaugePainter({
    required this.score,
    required this.isDark,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.91);

    final radius = math.min(
      size.width / 2 - 17,
      size.height * 0.79,
    );

    final rect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    const colors = [
      AppColors.red,
      Color(0xFFEA8C91),
      Color(0xFFD49B80),
      Color(0xFFE4C45A),
      Color(0xFFB6CB67),
      Colors.lightGreen,
      AppColors.green,
    ];

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..color = isDark
          ? const Color(0xFF30415F)
          : const Color(0xFFE1E8F2);

    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      trackPaint,
    );

    final gradientPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        tileMode: TileMode.clamp,
        colors: [
          Color(0xFFFF5364),
          Color(0xFFEA8C91),
          Color(0xFFD49B80),
          Color(0xFFE4C45A),
          Color(0xFFB6CB67),
          Color(0xFF61B99B),
          Color(0xFF35C98A),
        ],
        stops: [
          0.0,
          0.16,
          0.33,
          0.50,
          0.67,
          0.84,
          1.0,
        ],
      ).createShader(rect);

    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      gradientPaint,
    );

    final tickPaint = Paint()
      ..color = textColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;

    for (int i = 0; i <= 5; i++) {
      final angle = math.pi + (math.pi * i / 5);

      final inner = Offset(
        center.dx + (radius - 8) * math.cos(angle),
        center.dy + (radius - 8) * math.sin(angle),
      );

      final outer = Offset(
        center.dx + (radius + 3) * math.cos(angle),
        center.dy + (radius + 3) * math.sin(angle),
      );

      canvas.drawLine(inner, outer, tickPaint);

      final label = TextPainter(
        text: TextSpan(
          text: '${i * 20}',
          style: TextStyle(
            color: textColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelRadius = radius + 22;

      final labelPosition = Offset(
        center.dx + labelRadius * math.cos(angle) -
            label.width / 2,
        center.dy + labelRadius * math.sin(angle) -
            label.height / 2,
      );

      label.paint(canvas, labelPosition);
    }

    final indicatorAngle =
        math.pi + (math.pi * score.clamp(0, 100) / 100);

    final indicatorPosition = Offset(
      center.dx + radius * math.cos(indicatorAngle),
      center.dy + radius * math.sin(indicatorAngle),
    );

    final indicatorGlow = Paint()
      ..color = const Color(0xFFFF6474).withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        7,
      );

    canvas.drawCircle(
      indicatorPosition,
      10,
      indicatorGlow,
    );

    canvas.drawCircle(
      indicatorPosition,
      7,
      Paint()..color = Colors.white,
    );

    canvas.drawCircle(
      indicatorPosition,
      7,
      Paint()
        ..color = const Color(0xFFFF6474)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(
      covariant _FearGreedGaugePainter oldDelegate,
      ) {
    return oldDelegate.score != score ||
        oldDelegate.isDark != isDark ||
        oldDelegate.textColor != textColor;
  }
}

