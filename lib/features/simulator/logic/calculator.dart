import '../models/sim_inputs.dart';
import '../models/year_data.dart';

List<YearData> calcScenarios(SimInputs inputs) {
  final maxRate = inputs.maxRate / 100;
  final minRate = inputs.minRate / 100;
  final avgRate = inputs.avgRate / 100;
  final yearly = inputs.monthly * 12.0;

  double opt = inputs.principal.toDouble();
  double cen = inputs.principal.toDouble();
  double pes = inputs.principal.toDouble();
  double inv = inputs.principal.toDouble();

  final data = <YearData>[
    YearData(year: 0, optimistic: opt, central: cen, pessimistic: pes, invested: inv),
  ];

  for (var y = 1; y <= inputs.years; y++) {
    opt = opt * (1 + maxRate) + yearly;
    cen = cen * (1 + avgRate) + yearly;
    pes = pes * (1 + minRate) + yearly;
    inv = inv + yearly;
    data.add(YearData(
      year: y,
      optimistic: opt,
      central: cen,
      pessimistic: pes,
      invested: inv,
    ));
  }

  return data;
}
