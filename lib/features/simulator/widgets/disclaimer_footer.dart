import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DisclaimerFooter extends StatelessWidget {
  const DisclaimerFooter({super.key});

  @override
  Widget build(BuildContext context) {
    const notes = [
      'インフレ・税金・手数料は考慮していません。年次複利（年初積立）で計算しています。',
      '楽観・悲観は「平均年利の2倍」を上下限として機械的に設定した参考値です。実際の相場変動とは異なります。',
    ];
    const disclaimer =
        '本アプリは教育・学習目的のシミュレーションです。特定の金融商品を推奨するものではありません。将来のリターンを保証するものではなく、投資判断はご自身の責任で行ってください。';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: AppColors.border),
        const SizedBox(height: 8),
        ...notes.map((n) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('※ $n', style: const TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.6)),
            )),
        const SizedBox(height: 10),
        Text(disclaimer, style: const TextStyle(fontSize: 10, color: Color(0xFFC0C8D4), height: 1.7)),
        const SizedBox(height: 16),
      ],
    );
  }
}
