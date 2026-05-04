import 'package:flutter/foundation.dart';

@immutable
class SimInputs {
  const SimInputs({
    this.principal = 1000000,
    this.monthly = 30000,
    this.years = 20,
    this.avgRate = 7.0,
  });

  final int principal;
  final int monthly;
  final int years;
  final double avgRate;

  double get maxRate => avgRate * 2;
  double get minRate => -avgRate * 2;

  SimInputs copyWith({
    int? principal,
    int? monthly,
    int? years,
    double? avgRate,
  }) {
    return SimInputs(
      principal: principal ?? this.principal,
      monthly: monthly ?? this.monthly,
      years: years ?? this.years,
      avgRate: avgRate ?? this.avgRate,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SimInputs &&
          principal == other.principal &&
          monthly == other.monthly &&
          years == other.years &&
          avgRate == other.avgRate;

  @override
  int get hashCode => Object.hash(principal, monthly, years, avgRate);
}
