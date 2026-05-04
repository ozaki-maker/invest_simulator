import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sim_inputs.dart';
import '../models/year_data.dart';
import '../models/display_mode.dart';
import '../logic/calculator.dart';

// 入力状態
class SimInputsNotifier extends Notifier<SimInputs> {
  @override
  SimInputs build() => const SimInputs();

  void setPrincipal(int v) => state = state.copyWith(principal: v.clamp(0, 999999999));
  void setMonthly(int v) => state = state.copyWith(monthly: v.clamp(0, 9999999));
  void setYears(int v) => state = state.copyWith(years: v.clamp(1, 50));
  void setAvgRate(double v) => state = state.copyWith(avgRate: v.clamp(0.0, 50.0));
}

final simInputsProvider = NotifierProvider<SimInputsNotifier, SimInputs>(SimInputsNotifier.new);

// 計算結果（derivedでキャッシュ）
final scenariosProvider = Provider<List<YearData>>((ref) {
  final inputs = ref.watch(simInputsProvider);
  return calcScenarios(inputs);
});

// 最終年データ
final lastYearProvider = Provider<YearData?>((ref) {
  final scenarios = ref.watch(scenariosProvider);
  return scenarios.isEmpty ? null : scenarios.last;
});

// 表示モード
final displayModeProvider = StateProvider<DisplayMode>((ref) => DisplayMode.compare);
