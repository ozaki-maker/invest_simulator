import 'package:flutter/foundation.dart';

@immutable
class YearData {
  const YearData({
    required this.year,
    required this.normalValue,
    required this.crashValue,
    required this.invested,
    this.isCrashPeriod = false,
    this.isRecoveryPeriod = false,
  });

  final int year;
  final double normalValue;   // 暴落なし（通常複利）
  final double crashValue;    // 暴落あり（選択中のイベント適用）
  final double invested;      // 純粋な積立累計（元本のみ）
  final bool isCrashPeriod;
  final bool isRecoveryPeriod;
}
