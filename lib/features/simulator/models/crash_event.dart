import 'dart:math';
import 'package:flutter/foundation.dart';

@immutable
class CrashEvent {
  const CrashEvent({
    required this.id,
    required this.displayName,
    required this.period,
    required this.historicalContext,
    required this.crashDurationYears,
    required this.totalDeclineRate,
    required this.recoveryYears,
  });

  final String id;
  final String displayName;
  final String period;
  final String historicalContext;
  final int crashDurationYears;
  final double totalDeclineRate; // 0.57 = 57%下落
  final int? recoveryYears; // null = 事実上回復せず

  double get annualDeclineRate {
    return 1 - pow(1 - totalDeclineRate, 1 / crashDurationYears).toDouble();
  }
}

// 歴史的暴落プリセット一覧
final crashEventPresets = <CrashEvent>[
  const CrashEvent(
    id: 'lehman',
    displayName: 'リーマンショック',
    period: '2008-2009',
    historicalContext: '米国サブプライムローン問題に端を発した世界金融危機。S&P500が約2年で57%下落。',
    crashDurationYears: 2,
    totalDeclineRate: 0.57,
    recoveryYears: 4,
  ),
  const CrashEvent(
    id: 'dotcom',
    displayName: 'ITバブル崩壊',
    period: '2000-2002',
    historicalContext: 'インターネットバブルの崩壊。NASDAQは約80%、S&P500は約49%下落。',
    crashDurationYears: 2,
    totalDeclineRate: 0.49,
    recoveryYears: 5,
  ),
  const CrashEvent(
    id: 'covid',
    displayName: 'コロナショック',
    period: '2020',
    historicalContext: 'COVID-19パンデミックによる急落。S&P500が約1年で34%下落後、急速回復。',
    crashDurationYears: 1,
    totalDeclineRate: 0.34,
    recoveryYears: 1,
  ),
  const CrashEvent(
    id: 'japan_bubble',
    displayName: '日本バブル崩壊',
    period: '1990-1992',
    historicalContext: '日経平均が3年で約60%下落。その後の低迷期は「失われた30年」と呼ばれる。',
    crashDurationYears: 3,
    totalDeclineRate: 0.60,
    recoveryYears: 34,
  ),
  const CrashEvent(
    id: 'great_depression',
    displayName: '世界大恐慌',
    period: '1929-1932',
    historicalContext: '米国株式市場が3年で89%下落。回復まで22年以上を要した歴史上最大規模の暴落。',
    crashDurationYears: 3,
    totalDeclineRate: 0.89,
    recoveryYears: 22,
  ),
  const CrashEvent(
    id: 'tulip',
    displayName: 'チューリップバブル',
    period: '1637',
    historicalContext: 'オランダで起きた史上初のバブル崩壊。チューリップ球根が約1年で90%下落し、事実上回復しなかった。',
    crashDurationYears: 1,
    totalDeclineRate: 0.90,
    recoveryYears: null,
  ),
];
