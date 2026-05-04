import 'package:intl/intl.dart';

final _yen = NumberFormat('#,###', 'ja_JP');

String formatMan(double val) {
  final abs = val.abs();
  final sign = val < 0 ? '−' : '';
  if (abs >= 1e8) return '$sign${(abs / 1e8).toStringAsFixed(2)}億円';
  if (abs >= 10000) return '$sign${_yen.format((abs / 10000).round())}万円';
  return '$sign${_yen.format(abs.round())}円';
}

String formatGainPct(double final_, double invested) {
  if (invested == 0) return '—';
  final pct = ((final_ - invested) / invested * 100).round();
  return pct >= 0 ? '+$pct%' : '$pct%';
}

bool isGain(double final_, double invested) => final_ >= invested;
