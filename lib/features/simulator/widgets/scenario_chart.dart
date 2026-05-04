import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/display_mode.dart';
import '../models/year_data.dart';
import '../providers/simulator_provider.dart';
import '../widgets/mode_selector.dart';
import '../../../core/theme/app_theme.dart';

class ScenarioChart extends ConsumerWidget {
  const ScenarioChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(scenariosProvider);
    final mode = ref.watch(displayModeProvider);

    final bgColor = switch (mode) {
      DisplayMode.bear => const Color(0xFFFFF5F5),
      DisplayMode.bull => const Color(0xFFF0FFF4),
      _ => AppColors.surface,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Text(
              '資産推移グラフ',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const ModeSelector(),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: SizedBox(
              key: ValueKey(mode),
              height: 260,
              child: LineChart(_buildChart(data, mode)),
            ),
          ),
          const SizedBox(height: 12),
          _Legend(mode: mode),
        ],
      ),
    );
  }

  LineChartData _buildChart(List<YearData> data, DisplayMode mode) {
    final activeValues = switch (mode) {
      DisplayMode.bear => data.expand((d) => [d.pessimistic, d.invested]),
      DisplayMode.neutral => data.expand((d) => [d.central, d.invested]),
      DisplayMode.bull => data.expand((d) => [d.optimistic, d.invested]),
      DisplayMode.compare => data.expand((d) => [d.optimistic, d.central, d.pessimistic, d.invested]),
    };

    final valueList = activeValues.toList();
    final maxY = valueList.reduce((a, b) => a > b ? a : b);
    final minYRaw = valueList.reduce((a, b) => a < b ? a : b);
    final minY = minYRaw.clamp(double.negativeInfinity, 0.0);

    final bars = _buildBars(data, mode);
    final labels = _labelsFor(mode);
    final colors = _colorsFor(mode);

    return LineChartData(
      minX: 0,
      maxX: data.last.year.toDouble(),
      minY: minY < 0 ? minY * 1.1 : 0,
      maxY: maxY * 1.1,
      clipData: const FlClipData.all(),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: _niceInterval(maxY),
        getDrawingHorizontalLine: (_) => const FlLine(color: Color(0xFFF1F5F9), strokeWidth: 1),
      ),
      borderData: FlBorderData(
        show: true,
        border: const Border(
          bottom: BorderSide(color: AppColors.border),
          left: BorderSide(color: Colors.transparent),
        ),
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 56,
            interval: _niceInterval(maxY),
            getTitlesWidget: (v, _) => Text(
              _yLabel(v),
              style: GoogleFonts.jetBrainsMono(fontSize: 10, color: AppColors.textMuted),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: _xInterval(data.last.year.toDouble()),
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
          getTooltipItems: (spots) => spots.map((s) {
            final idx = s.barIndex;
            return LineTooltipItem(
              '${labels[idx]}: ${_yLabel(s.y)}',
              GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: colors[idx],
                fontWeight: FontWeight.w600,
              ),
            );
          }).toList(),
        ),
      ),
      lineBarsData: bars,
    );
  }

  List<LineChartBarData> _buildBars(List<YearData> data, DisplayMode mode) {
    final invested = _line(data, (d) => d.invested, const Color(0xFFCBD5E1), dashArray: [4, 5], width: 1.5);
    return switch (mode) {
      DisplayMode.bear => [
          _line(data, (d) => d.pessimistic, AppColors.pessimistic, dashArray: null, width: 2.5),
          invested,
        ],
      DisplayMode.neutral => [
          _line(data, (d) => d.central, AppColors.accent, dashArray: [8, 4], width: 2),
          invested,
        ],
      DisplayMode.bull => [
          _line(data, (d) => d.optimistic, AppColors.optimistic, dashArray: null, width: 2.5),
          invested,
        ],
      DisplayMode.compare => [
          _line(data, (d) => d.optimistic, AppColors.optimistic, dashArray: null, width: 2.5),
          _line(data, (d) => d.central, AppColors.accent, dashArray: [8, 4], width: 2),
          _line(data, (d) => d.pessimistic, AppColors.pessimistic, dashArray: null, width: 2.5),
          invested,
        ],
    };
  }

  List<String> _labelsFor(DisplayMode mode) => switch (mode) {
        DisplayMode.bear => ['悲観', '拠出'],
        DisplayMode.neutral => ['標準', '拠出'],
        DisplayMode.bull => ['楽観', '拠出'],
        DisplayMode.compare => ['楽観', '標準', '悲観', '拠出'],
      };

  List<Color> _colorsFor(DisplayMode mode) => switch (mode) {
        DisplayMode.bear => [AppColors.pessimistic, const Color(0xFFCBD5E1)],
        DisplayMode.neutral => [AppColors.accent, const Color(0xFFCBD5E1)],
        DisplayMode.bull => [AppColors.optimistic, const Color(0xFFCBD5E1)],
        DisplayMode.compare => [
            AppColors.optimistic,
            AppColors.accent,
            AppColors.pessimistic,
            const Color(0xFFCBD5E1),
          ],
      };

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
  const _Legend({required this.mode});
  final DisplayMode mode;

  @override
  Widget build(BuildContext context) {
    const all = [
      ('楽観シナリオ', AppColors.optimistic, false),
      ('標準シナリオ', AppColors.accent, true),
      ('悲観シナリオ', AppColors.pessimistic, false),
      ('累計拠出額', AppColors.invested, true),
    ];

    final items = switch (mode) {
      DisplayMode.bear => [all[2], all[3]],
      DisplayMode.neutral => [all[1], all[3]],
      DisplayMode.bull => [all[0], all[3]],
      DisplayMode.compare => [...all],
    };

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
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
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
      canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.color != color || old.dashed != dashed;
}
