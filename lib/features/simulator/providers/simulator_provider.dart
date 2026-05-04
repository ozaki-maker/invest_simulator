import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/crash_event.dart';
import '../models/sim_inputs.dart';
import '../models/year_data.dart';
import '../logic/calculator.dart';

class SimInputsNotifier extends Notifier<SimInputs> {
  @override
  SimInputs build() => const SimInputs();

  void setPrincipal(int v) => state = state.copyWith(principal: v.clamp(0, 999999999));
  void setMonthly(int v) => state = state.copyWith(monthly: v.clamp(0, 9999999));
  void setYears(int v) {
    final newYears = v.clamp(1, 50);
    // crashYear が新しい years を超えないよう調整
    final newCrashYear = state.crashYear.clamp(1, newYears);
    state = state.copyWith(years: newYears, crashYear: newCrashYear);
  }

  void setAvgRate(double v) => state = state.copyWith(avgRate: v.clamp(0.0, 50.0));

  void setCrashEvent(CrashEvent? event) =>
      state = state.copyWith(crashEvent: event);

  void setCrashYear(int v) =>
      state = state.copyWith(crashYear: v.clamp(1, state.years));
}

final simInputsProvider = NotifierProvider<SimInputsNotifier, SimInputs>(SimInputsNotifier.new);

final scenariosProvider = Provider<List<YearData>>((ref) {
  final inputs = ref.watch(simInputsProvider);
  return calcScenarios(inputs);
});

final lastYearProvider = Provider<YearData?>((ref) {
  final scenarios = ref.watch(scenariosProvider);
  return scenarios.isEmpty ? null : scenarios.last;
});
