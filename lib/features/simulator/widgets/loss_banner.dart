import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/simulator_provider.dart';
import '../data/equivalent_items.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatter.dart';

class LossBanner extends ConsumerWidget {
  const LossBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastYearProvider);
    if (last == null) return const SizedBox.shrink();

    final invested = last.invested;
    final pessimistic = last.pessimistic;
    final loss = invested - pessimistic;

    if (loss <= 0) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.pessimisticBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.pessimisticBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '悲観シナリオでも元本割れなし',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.pessimistic),
            ),
            const SizedBox(height: 4),
            Text(
              '最悪ケースでも ${formatMan(pessimistic - invested)} の利益',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final pct = (loss / invested * 100).round();
    final items = equivalentItems(loss);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.pessimisticBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.pessimisticBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '失う可能性のある金額',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pessimistic,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatMan(loss),
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pessimistic,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '投資元本に対して −$pct%',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  color: AppColors.pessimistic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'この金額で買えたもの',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Text(item.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ),
                      Text(
                        item.quantityText(loss),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
