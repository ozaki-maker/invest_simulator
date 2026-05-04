import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';

class DerivedBanner extends ConsumerWidget {
  const DerivedBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputs = ref.watch(simInputsProvider);
    final maxRate = inputs.maxRate;
    final minRate = inputs.avgRate * 2; // 表示用（絶対値）

    return Container(
      decoration: BoxDecoration(
        color: AppColors.centralBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.centralBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '自動算出されるシナリオ幅',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1D4ED8)),
                ),
                const SizedBox(height: 2),
                const Text(
                  '平均年利の2倍が上下限',
                  style: TextStyle(fontSize: 11, color: Color(0xFF3B82F6)),
                ),
              ],
            ),
          ),
          _RateChip(
            label: '楽観（最大）',
            value: '+${maxRate.toStringAsFixed(maxRate % 1 == 0 ? 0 : 1)}%',
            color: AppColors.optimistic,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('↔', style: TextStyle(fontSize: 18, color: Colors.blue.shade200)),
          ),
          _RateChip(
            label: '悲観（最小）',
            value: '−${minRate.toStringAsFixed(minRate % 1 == 0 ? 0 : 1)}%',
            color: AppColors.pessimistic,
          ),
        ],
      ),
    );
  }
}

class _RateChip extends StatelessWidget {
  const _RateChip({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF3B82F6))),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
