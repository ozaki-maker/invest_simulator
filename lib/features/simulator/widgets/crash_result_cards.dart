import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/crash_event.dart';
import '../models/year_data.dart';
import '../providers/simulator_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatter.dart';

class CrashResultCards extends ConsumerWidget {
  const CrashResultCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inputs = ref.watch(simInputsProvider);
    final data = ref.watch(scenariosProvider);
    final crash = inputs.crashEvent;

    if (crash == null) {
      return _NormalResultCard(data: data.last, invested: data.last.invested);
    }

    return _CrashResultSection(
      crash: crash,
      inputs: inputs,
      data: data,
    );
  }
}

// 暴落なし: シンプルな結果カード
class _NormalResultCard extends StatelessWidget {
  const _NormalResultCard({required this.data, required this.invested});
  final YearData data;
  final double invested;

  @override
  Widget build(BuildContext context) {
    final gain = data.normalValue - invested;
    final isPositive = gain >= 0;

    return _Card(
      title: 'シミュレーション結果',
      child: Column(
        children: [
          _ResultRow(
            label: '最終資産',
            value: formatMan(data.normalValue),
            valueColor: AppColors.accent,
            large: true,
          ),
          const SizedBox(height: 8),
          _ResultRow(
            label: '累計拠出額',
            value: formatMan(invested),
            valueColor: AppColors.textSecondary,
          ),
          const Divider(color: AppColors.border, height: 20),
          _ResultRow(
            label: '運用益',
            value: '${isPositive ? '+' : ''}${formatMan(gain)} (${formatGainPct(data.normalValue, invested)})',
            valueColor: isPositive ? AppColors.optimistic : AppColors.pessimistic,
          ),
        ],
      ),
    );
  }
}

// 暴落あり: 3層構造
class _CrashResultSection extends StatelessWidget {
  const _CrashResultSection({
    required this.crash,
    required this.inputs,
    required this.data,
  });

  final CrashEvent crash;
  final dynamic inputs;
  final List<YearData> data;

  @override
  Widget build(BuildContext context) {
    final crashYear = inputs.crashYear as int;
    final totalYears = inputs.years as int;

    // 暴落直前（crashYear - 1）と暴落直後（crashYear + crashDuration - 1）
    final beforeIdx = (crashYear - 1).clamp(0, data.length - 1);
    final afterIdx = (crashYear + crash.crashDurationYears - 1).clamp(0, data.length - 1);
    final lastData = data.last;

    final valueBefore = data[beforeIdx].crashValue;
    final valueAfter = data[afterIdx].crashValue;
    final loss = valueBefore - valueAfter;
    final lossRatio = valueBefore > 0 ? (loss / valueBefore * 100) : 0.0;

    // 何ヶ月分の積立が消えたか
    final monthly = inputs.monthly as int;
    final monthsLost = monthly > 0 ? (loss / monthly).round() : 0;

    // 回復年の計算
    final crashEndYear = crashYear + crash.crashDurationYears - 1;
    final recoveryCompleteYear = crash.recoveryYears != null
        ? crashEndYear + crash.recoveryYears!
        : null;
    final recoveryAge = recoveryCompleteYear != null
        ? '運用$recoveryCompleteYear年目'
        : null;
    final willRecover = recoveryCompleteYear != null && recoveryCompleteYear <= totalYears;

    return Column(
      children: [
        // Layer 1: 暴落直後の現実
        _Card(
          title: '${crash.displayName}発生（運用$crashYear年目）',
          titleColor: AppColors.pessimistic,
          child: Column(
            children: [
              _ResultRow(
                label: '暴落直前の資産',
                value: formatMan(valueBefore),
                valueColor: AppColors.textSecondary,
              ),
              const SizedBox(height: 6),
              _ResultRow(
                label: '暴落直後の資産',
                value: formatMan(valueAfter),
                valueColor: AppColors.pessimistic,
                large: true,
              ),
              const Divider(color: AppColors.border, height: 20),
              _ResultRow(
                label: '損失額',
                value: '−${formatMan(loss)}',
                valueColor: AppColors.pessimistic,
              ),
              const SizedBox(height: 4),
              _ResultRow(
                label: '下落率',
                value: '${lossRatio.toStringAsFixed(1)}%',
                valueColor: AppColors.pessimistic,
              ),
              if (monthly > 0) ...[
                const SizedBox(height: 4),
                _ResultRow(
                  label: '積立に換算すると',
                  value: '約$monthsLost ヶ月分が消失',
                  valueColor: AppColors.pessimistic,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Layer 2: 回復までの時間
        _Card(
          title: '歴史的な回復期間',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (crash.recoveryYears != null) ...[
                _ResultRow(
                  label: '過去の回復実績',
                  value: '約${crash.recoveryYears}年',
                  valueColor: AppColors.accent,
                ),
                const SizedBox(height: 8),
                if (recoveryAge != null)
                  _ResultRow(
                    label: '暴落前水準に戻るのは',
                    value: recoveryAge,
                    valueColor: AppColors.accent,
                    large: true,
                  ),
                const SizedBox(height: 8),
                willRecover
                    ? _StatusBanner(
                        color: AppColors.optimistic,
                        bgColor: const Color(0xFFF0FDF4),
                        borderColor: const Color(0xFFBBF7D0),
                        icon: '✓',
                        text: '運用終了（$totalYears年）までに回復する見込みです',
                      )
                    : _StatusBanner(
                        color: AppColors.pessimistic,
                        bgColor: const Color(0xFFFEF2F2),
                        borderColor: const Color(0xFFFECACA),
                        icon: '⚠',
                        text: '運用終了（$totalYears年）までに回復しない可能性が高いです',
                      ),
              ] else ...[
                _StatusBanner(
                  color: AppColors.pessimistic,
                  bgColor: const Color(0xFFFEF2F2),
                  borderColor: const Color(0xFFFECACA),
                  icon: '⚠',
                  text: 'この暴落からの回復例は歴史上ほぼ存在しません。\n全ての暴落から回復するとは限らないという事実です。',
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Layer 3: 機会損失（暴落なしとの比較）
        _Card(
          title: 'もし暴落がなかったら',
          child: Column(
            children: [
              _ResultRow(
                label: '$totalYears年後の資産（暴落あり）',
                value: formatMan(lastData.crashValue),
                valueColor: AppColors.pessimistic,
              ),
              const SizedBox(height: 6),
              _ResultRow(
                label: '$totalYears年後の資産（暴落なし）',
                value: formatMan(lastData.normalValue),
                valueColor: AppColors.accent,
              ),
              const Divider(color: AppColors.border, height: 20),
              _ResultRow(
                label: '暴落1つに奪われた金額',
                value: formatMan((lastData.normalValue - lastData.crashValue).abs()),
                valueColor: AppColors.pessimistic,
                large: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.titleColor});
  final String title;
  final Widget child;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: titleColor ?? AppColors.textSecondary,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.large = false,
  });
  final String label;
  final String value;
  final Color valueColor;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: large ? 18 : 14,
            fontWeight: large ? FontWeight.w700 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.icon,
    required this.text,
  });
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$icon ', style: TextStyle(fontSize: 14, color: color)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: color, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
