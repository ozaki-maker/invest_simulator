import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/crash_event.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';

class CrashSettingsCard extends ConsumerWidget {
  const CrashSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputs = ref.watch(simInputsProvider);
    final notifier = ref.read(simInputsProvider.notifier);
    final selectedCrash = inputs.crashEvent;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selectedCrash != null
              ? AppColors.pessimistic.withValues(alpha: 0.4)
              : AppColors.border,
        ),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '暴落シミュレーション',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              if (selectedCrash != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.pessimistic.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    '有効',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.pessimistic,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'どの暴落を経験しますか？',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          _CrashDropdown(
            selected: selectedCrash,
            onChanged: (event) => notifier.setCrashEvent(event),
          ),
          if (selectedCrash != null) ...[
            const SizedBox(height: 16),
            _CrashYearSlider(
              crashEvent: selectedCrash,
              crashYear: inputs.crashYear,
              totalYears: inputs.years,
              onChanged: (y) => notifier.setCrashYear(y),
            ),
            const SizedBox(height: 12),
            _CrashEventInfo(event: selectedCrash),
          ],
        ],
      ),
    );
  }
}

class _CrashDropdown extends StatelessWidget {
  const _CrashDropdown({required this.selected, required this.onChanged});
  final CrashEvent? selected;
  final ValueChanged<CrashEvent?> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = <DropdownMenuItem<CrashEvent?>>[
      const DropdownMenuItem(
        value: null,
        child: Text('暴落なし（通常シミュレーション）'),
      ),
      ...crashEventPresets.map((e) => DropdownMenuItem(
            value: e,
            child: Text('${e.displayName}（${e.period}）'),
          )),
    ];

    final borderColor = selected != null
        ? AppColors.pessimistic.withValues(alpha: 0.5)
        : AppColors.border;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<CrashEvent?>(
        value: selected,
        items: items,
        onChanged: onChanged,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        style: const TextStyle(
          fontSize: 14,
          color: AppColors.textPrimary,
          fontFamily: 'Inter',
        ),
      ),
    );
  }
}

class _CrashYearSlider extends StatelessWidget {
  const _CrashYearSlider({
    required this.crashEvent,
    required this.crashYear,
    required this.totalYears,
    required this.onChanged,
  });
  final CrashEvent crashEvent;
  final int crashYear;
  final int totalYears;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '何年目に発生？',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            Text(
              '運用$crashYear年目',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.pessimistic,
            inactiveTrackColor: AppColors.pessimistic.withValues(alpha: 0.2),
            thumbColor: AppColors.pessimistic,
            overlayColor: AppColors.pessimistic.withValues(alpha: 0.12),
            trackHeight: 3,
          ),
          child: Slider(
            value: crashYear.toDouble(),
            min: 1,
            max: totalYears.toDouble(),
            divisions: totalYears - 1,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFFED7AA)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('💡 ', style: TextStyle(fontSize: 13)),
              Expanded(
                child: Text(
                  '運用10〜20年目（30〜40代に相当する時期）に発生すると、'
                  '最も大きな損失イメージが得られます。',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF92400E),
                    height: 1.5,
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

class _CrashEventInfo extends StatelessWidget {
  const _CrashEventInfo({required this.event});
  final CrashEvent event;

  @override
  Widget build(BuildContext context) {
    final recoveryText = event.recoveryYears != null
        ? '約${event.recoveryYears}年'
        : '事実上回復せず';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                event.displayName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.pessimistic,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                event.period,
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            event.historicalContext,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 8),
          _InfoRow('下落期間', '${event.crashDurationYears}年'),
          _InfoRow('総下落率', '${(event.totalDeclineRate * 100).toStringAsFixed(0)}%'),
          _InfoRow('歴史的な回復期間', recoveryText),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.pessimistic,
            ),
          ),
        ],
      ),
    );
  }
}
