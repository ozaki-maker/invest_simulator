import '../models/sim_inputs.dart';
import '../models/year_data.dart';

List<YearData> calcScenarios(SimInputs inputs) {
  final rate = inputs.avgRate / 100;
  final yearly = inputs.monthly * 12.0;
  final crash = inputs.crashEvent;

  double normal = inputs.principal.toDouble();
  double crashVal = inputs.principal.toDouble();
  double inv = inputs.principal.toDouble();

  final data = <YearData>[
    YearData(
      year: 0,
      normalValue: normal,
      crashValue: crashVal,
      invested: inv,
    ),
  ];

  for (var y = 1; y <= inputs.years; y++) {
    normal = normal * (1 + rate) + yearly;
    inv = inv + yearly;

    bool isCrashPeriod = false;
    bool isRecoveryPeriod = false;

    if (crash == null) {
      // 暴落なし: crashValue = normalValue と同じ
      crashVal = normal;
    } else {
      final crashStart = inputs.crashYear;
      final crashEnd = crashStart + crash.crashDurationYears - 1;
      final recoveryEnd = crash.recoveryYears != null
          ? crashEnd + crash.recoveryYears!
          : inputs.years + 1; // 事実上回復なし

      if (y >= crashStart && y <= crashEnd) {
        // 暴落中: 年次下落率を適用しながら積立は継続
        isCrashPeriod = true;
        crashVal = crashVal * (1 - crash.annualDeclineRate) + yearly;
      } else if (y > crashEnd && y <= recoveryEnd) {
        // 回復中: 通常の年利で複利成長
        isRecoveryPeriod = true;
        crashVal = crashVal * (1 + rate) + yearly;
      } else {
        // 暴落前 or 完全回復後: 通常の年利
        crashVal = crashVal * (1 + rate) + yearly;
      }
    }

    data.add(YearData(
      year: y,
      normalValue: normal,
      crashValue: crashVal,
      invested: inv,
      isCrashPeriod: isCrashPeriod,
      isRecoveryPeriod: isRecoveryPeriod,
    ));
  }

  return data;
}
