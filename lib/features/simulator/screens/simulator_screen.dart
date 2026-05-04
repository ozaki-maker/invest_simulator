import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../models/display_mode.dart';
import '../providers/simulator_provider.dart';
import '../widgets/input_card.dart';
import '../widgets/derived_banner.dart';
import '../widgets/scenario_chart.dart';
import '../widgets/summary_cards.dart';
import '../widgets/loss_banner.dart';
import '../widgets/disclaimer_footer.dart';

class SimulatorScreen extends ConsumerWidget {
  const SimulatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(displayModeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: AppColors.border,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 4,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              '積立投資シミュレーター',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InputCard(),
              const SizedBox(height: 12),
              const DerivedBanner(),
              const SizedBox(height: 12),
              const ScenarioChart(),
              const SizedBox(height: 12),
              if (mode == DisplayMode.bear) ...[
                const LossBanner(),
                const SizedBox(height: 12),
              ],
              const SummaryCards(),
              const SizedBox(height: 16),
              const DisclaimerFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
