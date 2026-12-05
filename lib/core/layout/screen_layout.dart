/// Layout class derived from the available width.
enum ScreenLayout {
  compact,
  medium,
  expanded;

  static const _twoColumnMinWidth = 720.0;
  static const _expandedMinWidth = 1024.0;

  factory ScreenLayout.fromWidth(double width) {
    if (width >= _expandedMinWidth) return ScreenLayout.expanded;
    if (width >= _twoColumnMinWidth) return ScreenLayout.medium;
    return ScreenLayout.compact;
  }

  double get horizontalPadding => switch (this) {
    ScreenLayout.compact => 16,
    ScreenLayout.medium => 24,
    ScreenLayout.expanded => 32,
  };

  /// Form and repayment summary sit side by side from the medium layout up.
  bool get showsSideBySideCards => this != ScreenLayout.compact;
}
