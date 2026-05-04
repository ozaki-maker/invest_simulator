import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/input_card.dart';
import '../widgets/crash_settings_card.dart';
import '../widgets/scenario_chart.dart';
import '../widgets/crash_result_cards.dart';
import '../widgets/disclaimer_footer.dart';

class SimulatorScreen extends StatelessWidget {
  const SimulatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              InputCard(),
              SizedBox(height: 12),
              CrashSettingsCard(),
              SizedBox(height: 12),
              ScenarioChart(),
              SizedBox(height: 12),
              CrashResultCards(),
              SizedBox(height: 16),
              DisclaimerFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
