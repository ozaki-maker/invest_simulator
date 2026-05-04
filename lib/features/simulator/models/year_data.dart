import 'package:flutter/foundation.dart';

@immutable
class YearData {
  const YearData({
    required this.year,
    required this.optimistic,
    required this.central,
    required this.pessimistic,
    required this.invested,
  });

  final int year;
  final double optimistic;
  final double central;
  final double pessimistic;
  final double invested;
}
