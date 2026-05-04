enum DisplayMode { bear, neutral, bull, compare }

extension DisplayModeX on DisplayMode {
  String get label => switch (this) {
        DisplayMode.bear => '悲観',
        DisplayMode.neutral => '平均',
        DisplayMode.bull => '楽観',
        DisplayMode.compare => '比較',
      };
}
