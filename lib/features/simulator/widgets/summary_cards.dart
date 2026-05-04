import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/display_mode.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatter.dart';

class SummaryCards extends ConsumerWidget {
  const SummaryCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastYearProvider);
    final inputs = ref.watch(simInputsProvider);
    final mode = ref.watch(displayModeProvider);

    if (last == null) return const SizedBox.shrink();

    final invested = last.invested;

    final cards = [
      _CardData(
        label: '楽観シナリオ',
        sub: '年利 +${inputs.maxRate.toStringAsFixed(inputs.maxRate % 1 == 0 ? 0 : 1)}%',
        value: last.optimistic,
        invested: invested,
        accentColor: AppColors.optimistic,
        bgColor: AppColors.optimisticBg,
        borderColor: AppColors.optimisticBorder,
        showGain: true,
      ),
      _CardData(
        label: '標準シナリオ',
        sub: '年利 +${inputs.avgRate.toStringAsFixed(inputs.avgRate % 1 == 0 ? 0 : 1)}%',
        value: last.central,
        invested: invested,
        accentColor: AppColors.accent,
        bgColor: AppColors.centralBg,
        borderColor: AppColors.centralBorder,
        showGain: true,
      ),
      _CardData(
        label: '悲観シナリオ',
        sub: '年利 −${(inputs.avgRate * 2).toStringAsFixed(inputs.avgRate % 1 == 0 ? 0 : 1)}%',
        value: last.pessimistic,
        invested: invested,
        accentColor: AppColors.pessimistic,
        bgColor: AppColors.pessimisticBg,
        borderColor: AppColors.pessimisticBorder,
        showGain: true,
      ),
      _CardData(
        label: '累計拠出額',
        sub: '${inputs.years}年間の合計',
        value: invested,
        invested: invested,
        accentColor: AppColors.neutral,
        bgColor: AppColors.investedBg,
        borderColor: AppColors.investedBorder,
        showGain: false,
      ),
    ];

    final highlightIdx = switch (mode) {
      DisplayMode.bull => 0,
      DisplayMode.neutral => 1,
      DisplayMode.bear => 2,
      DisplayMode.compare => null,
    };

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                data: cards[0],
                highlighted: highlightIdx == 0,
                dimmed: highlightIdx != null && highlightIdx != 0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                data: cards[1],
                highlighted: highlightIdx == 1,
                dimmed: highlightIdx != null && highlightIdx != 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                data: cards[2],
                highlighted: highlightIdx == 2,
                dimmed: highlightIdx != null && highlightIdx != 2,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                data: cards[3],
                highlighted: false,
                dimmed: highlightIdx != null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardData {
  const _CardData({
    required this.label,
    required this.sub,
    required this.value,
    required this.invested,
    required this.accentColor,
    required this.bgColor,
    required this.borderColor,
    required this.showGain,
  });

  final String label;
  final String sub;
  final double value;
  final double invested;
  final Color accentColor;
  final Color bgColor;
  final Color borderColor;
  final bool showGain;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.data,
    this.highlighted = false,
    this.dimmed = false,
  });

  final _CardData data;
  final bool highlighted;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final gainText = formatGainPct(data.value, data.invested);
    final gain = isGain(data.value, data.invested);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: dimmed ? 0.45 : 1.0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: data.bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlighted ? const Color(0xFFD97706) : data.borderColor,
            width: highlighted ? 2 : 1,
          ),
          boxShadow: highlighted
              ? const [BoxShadow(color: Color(0x30D97706), blurRadius: 8, offset: Offset(0, 2))]
              : null,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: data.accentColor),
            ),
            const SizedBox(height: 2),
            Text(data.sub, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            const SizedBox(height: 8),
            Text(
              formatMan(data.value),
              style: GoogleFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (data.showGain) ...[
              const SizedBox(height: 4),
              Text(
                '元本比 $gainText',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  color: gain ? AppColors.optimistic : AppColors.pessimistic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
