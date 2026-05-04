class EquivalentItem {
  const EquivalentItem({
    required this.emoji,
    required this.label,
    required this.unitPrice,
    required this.unitSuffix,
  });

  final String emoji;
  final String label;
  final double unitPrice;
  final String unitSuffix;

  String quantityText(double amount) {
    final n = amount / unitPrice;
    if (n >= 100) return '${n.round()}$unitSuffix';
    if (n >= 10) return '${n.toStringAsFixed(0)}$unitSuffix';
    return '${n.toStringAsFixed(1)}$unitSuffix';
  }
}

List<EquivalentItem> equivalentItems(double lossAmount) {
  if (lossAmount < 1000000) {
    return const [
      EquivalentItem(emoji: '✈️', label: '国内旅行', unitPrice: 50000, unitSuffix: '回分'),
      EquivalentItem(emoji: '🍽️', label: '高級ディナー', unitPrice: 20000, unitSuffix: '回分'),
      EquivalentItem(emoji: '📱', label: '最新スマートフォン', unitPrice: 150000, unitSuffix: '台分'),
    ];
  } else if (lossAmount < 5000000) {
    return const [
      EquivalentItem(emoji: '🌏', label: '海外旅行', unitPrice: 300000, unitSuffix: '回分'),
      EquivalentItem(emoji: '🚗', label: '新車（普通車）', unitPrice: 2500000, unitSuffix: '台分'),
      EquivalentItem(emoji: '🎓', label: '子供の大学学費', unitPrice: 1000000, unitSuffix: '年分'),
    ];
  } else if (lossAmount < 20000000) {
    return const [
      EquivalentItem(emoji: '🚗', label: '新車', unitPrice: 2500000, unitSuffix: '台分'),
      EquivalentItem(emoji: '🎓', label: '子供の大学費用（4年）', unitPrice: 4000000, unitSuffix: '人分'),
      EquivalentItem(emoji: '🏠', label: 'マンション頭金', unitPrice: 5000000, unitSuffix: '件分'),
      EquivalentItem(emoji: '🌏', label: '海外旅行', unitPrice: 300000, unitSuffix: '回分'),
    ];
  } else if (lossAmount < 100000000) {
    return const [
      EquivalentItem(emoji: '🏡', label: '一戸建て住宅', unitPrice: 30000000, unitSuffix: '軒分'),
      EquivalentItem(emoji: '👴', label: '老後資金（月25万×12ヶ月）', unitPrice: 3000000, unitSuffix: '年分'),
      EquivalentItem(emoji: '🎓', label: '私立中高一貫＋大学', unitPrice: 8000000, unitSuffix: '人分'),
    ];
  } else {
    return const [
      EquivalentItem(emoji: '🏡', label: '一戸建て住宅', unitPrice: 30000000, unitSuffix: '軒分'),
      EquivalentItem(emoji: '💰', label: '一生涯の生活費（平均）', unitPrice: 250000000, unitSuffix: '人分'),
      EquivalentItem(emoji: '👫', label: '老後夫婦の生活費', unitPrice: 3000000, unitSuffix: '年分'),
    ];
  }
}
