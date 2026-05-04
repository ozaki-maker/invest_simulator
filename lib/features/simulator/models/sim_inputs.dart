import 'package:flutter/foundation.dart';
import 'crash_event.dart';

@immutable
class SimInputs {
  const SimInputs({
    this.principal = 1000000,
    this.monthly = 30000,
    this.years = 20,
    this.avgRate = 7.0,
    this.crashEvent,
    this.crashYear = 10,
  });

  final int principal;
  final int monthly;
  final int years;
  final double avgRate;
  final CrashEvent? crashEvent;
  final int crashYear;

  SimInputs copyWith({
    int? principal,
    int? monthly,
    int? years,
    double? avgRate,
    Object? crashEvent = _sentinel,
    int? crashYear,
  }) {
    return SimInputs(
      principal: principal ?? this.principal,
      monthly: monthly ?? this.monthly,
      years: years ?? this.years,
      avgRate: avgRate ?? this.avgRate,
      crashEvent: crashEvent == _sentinel ? this.crashEvent : crashEvent as CrashEvent?,
      crashYear: crashYear ?? this.crashYear,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SimInputs &&
          principal == other.principal &&
          monthly == other.monthly &&
          years == other.years &&
          avgRate == other.avgRate &&
          crashEvent?.id == other.crashEvent?.id &&
          crashYear == other.crashYear;

  @override
  int get hashCode => Object.hash(principal, monthly, years, avgRate, crashEvent?.id, crashYear);
}

// copyWith で null を渡せるようにするためのセンチネル
const Object _sentinel = Object();
