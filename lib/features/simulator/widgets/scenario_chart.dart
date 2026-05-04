import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/year_data.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';

class ScenarioChart extends ConsumerWidget {
  const ScenarioChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(scenariosProvider);
    final inputs = ref.watch(simInputsProvider);
    final hasCrash = inputs.crashEvent != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: hasCrash ? const Color(0xFFFFF8F8) : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasCrash
              ? AppColors.pessimistic.withValues(alpha: 0.25)
              : AppColors.border,
        ),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              '資産推移グラフ',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 260,
            child: LineChart(_buildChart(data, hasCrash, inputs.crashYear, inputs.crashEvent?.crashDurationYears ?? 0, inputs.crashEvent?.recoveryYears)),
          ),
          const SizedBox(height: 12),
          _Legend(hasCrash: hasCrash),
        ],
      ),
    );
  }

  LineChartData _buildChart(
    List<YearData> data,
    bool hasCrash,
    int crashYear,
    int crashDuration,
    int? recoveryYears,
  ) {
    final allValues = data.expand((d) => hasCrash
        ? [d.normalValue, d.crashValue, d.invested]
        : [d.normalValue, d.invested]);
    final valueList = allValues.toList();
    final maxY = valueList.reduce((a, b) => a > b ? a : b);
    final minYRaw = valueList.reduce((a, b) => a < b ? a : b);
    final minY = minYRaw < 0 ? minYRaw * 1.1 : 0.0;
    final maxX = data.last.year.toDouble();

    final bars = _buildBars(data, hasCrash);
    final rangeAnnotations = hasCrash
        ? _buildRangeAnnotations(crashYear, crashDuration, recoveryYears, data.last.year)
        : null;

    return LineChartData(
      minX: 0,
      maxX: maxX,
      minY: minY,
      maxY: maxY * 1.1,
      clipData: const FlClipData.all(),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: _niceInterval(maxY),
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: Color(0xFFF1F5F9), strokeWidth: 1),
      ),
      borderData: FlBorderData(
        show: true,
        border: const Border(
          bottom: BorderSide(color: AppColors.border),
          left: BorderSide(color: Colors.transparent),
        ),
      ),
      rangeAnnotations: rangeAnnotations,
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 56,
            interval: _niceInterval(maxY),
            getTitlesWidget: (v, _) => Text(
              _yLabel(v),
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 10, color: AppColors.textMuted),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: _xInterval(maxX),
            getTitlesWidget: (v, _) => Text(
              '${v.toInt()}',
              style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
            ),
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => AppColors.surface,
          tooltipBorder: const BorderSide(color: AppColors.border),
          tooltipRoundedRadius: 8,
          getTooltipItems: (spots) {
            final labels = hasCrash
                ? ['暴落あり', '暴落なし', '拠出']
                : ['運用結果', '拠出'];
            final colors = hasCrash
                ? [AppColors.pessimistic, AppColors.accent, AppColors.invested]
                : [AppColors.accent, AppColors.invested];
            return spots.map((s) {
              final idx = s.barIndex;
              return LineTooltipItem(
                '${labels[idx]}: ${_yLabel(s.y)}',
                GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: colors[idx],
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList();
          },
        ),
      ),
      lineBarsData: bars,
    );
  }

  RangeAnnotations _buildRangeAnnotations(
    int crashYear,
    int crashDuration,
    int? recoveryYears,
    int totalYears,
  ) {
    final crashEnd = (crashYear + crashDuration - 1).clamp(crashYear, totalYears);
    final recoveryEnd = recoveryYears != null
        ? (crashEnd + recoveryYears).clamp(crashEnd, totalYears)
        : totalYears;

    return RangeAnnotations(
      verticalRangeAnnotations: [
        // 暴落期間: 薄い赤
        VerticalRangeAnnotation(
          x1: (crashYear - 0.5).toDouble(),
          x2: (crashEnd + 0.5).toDouble().clamp(0, totalYears.toDouble()),
          color: AppColors.pessimistic.withValues(alpha: 0.08),
        ),
        // 回復期間: 薄い黄色
        if (recoveryYears != null && recoveryEnd > crashEnd)
          VerticalRangeAnnotation(
            x1: (crashEnd + 0.5).toDouble(),
            x2: recoveryEnd.toDouble().clamp(0, totalYears.toDouble()),
            color: const Color(0xFFFEF9C3).withValues(alpha: 0.6),
          ),
      ],
    );
  }

  List<LineChartBarData> _buildBars(List<YearData> data, bool hasCrash) {
    final invested = _line(
      data,
      (d) => d.invested,
      AppColors.invested,
      dashArray: [4, 5],
      width: 1.5,
    );

    if (!hasCrash) {
      return [
        _line(data, (d) => d.normalValue, AppColors.accent,
            dashArray: null, width: 2.5),
        invested,
      ];
    }

    // 暴落ありの場合: crashValueラインの色を期間で変える
    final crashSpots = data.map((d) => FlSpot(d.year.toDouble(), d.crashValue)).toList();
    final crashLine = LineChartBarData(
      spots: crashSpots,
      color: AppColors.pessimistic,
      barWidth: 2.5,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );

    final normalLine = _line(
      data,
      (d) => d.normalValue,
      AppColors.accent,
      dashArray: [8, 4],
      width: 1.5,
    );

    return [crashLine, normalLine, invested];
  }

  LineChartBarData _line(
    List<YearData> data,
    double Function(YearData) val,
    Color color, {
    List<int>? dashArray,
    required double width,
  }) {
    return LineChartBarData(
      spots: data.map((d) => FlSpot(d.year.toDouble(), val(d))).toList(),
      color: color,
      barWidth: width,
      dashArray: dashArray,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: false),
    );
  }

  double _niceInterval(double maxY) {
    if (maxY <= 0) return 1;
    final rough = maxY / 4;
    final mag = (rough / 10000).ceil() * 10000;
    return mag < 10000 ? 10000 : mag.toDouble();
  }

  double _xInterval(double maxX) {
    if (maxX <= 10) return 1;
    if (maxX <= 20) return 5;
    return 10;
  }

  String _yLabel(double v) {
    final man = v / 10000;
    if (man.abs() >= 10000) return '${(man / 10000).toStringAsFixed(1)}億';
    if (man.abs() >= 1000) return '${(man / 1000).toStringAsFixed(0)}千万';
    if (man.abs() >= 1) return '${man.round()}万';
    return v.round().toString();
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.hasCrash});
  final bool hasCrash;

  @override
  Widget build(BuildContext context) {
    final items = hasCrash
        ? const [
            ('暴落ありシナリオ', AppColors.pessimistic, false),
            ('暴落なしシナリオ', AppColors.accent, true),
            ('累計拠出額', AppColors.invested, true),
          ]
        : const [
            ('運用結果', AppColors.accent, false),
            ('累計拠出額', AppColors.invested, true),
          ];

    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: items.map((item) {
        final (label, color, dashed) = item;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LegendLine(color: color, dashed: dashed),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        );
      }).toList(),
    );
  }
}

class _LegendLine extends StatelessWidget {
  const _LegendLine({required this.color, required this.dashed});
  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(24, 2),
      painter: _LinePainter(color: color, dashed: dashed),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.color, required this.dashed});
  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    if (dashed) {
      double x = 0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, size.height / 2),
          Offset((x + 5).clamp(0, size.width), size.height / 2),
          paint,
        );
        x += 9;
      }
    } else {
      canvas.drawLine(
          Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.color != color || old.dashed != dashed;
}
