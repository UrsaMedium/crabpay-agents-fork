/// Tunable coefficients for [AppLayoutState].
///
/// Every metric is derived as `cappedWidth * coefficient`, so changing a value
/// here changes it consistently for every screen in the app.
class AppLayoutConfig {
  /// Lower bound applied to the resolved width, so very small windows still
  /// get a usable layout.
  final double minWidth;

  /// Width used for every calculation. Wider windows (web, tablets in
  /// landscape) are treated as if they were this wide.
  final double maxWidth;

  /// Width used before the platform reports real metrics (first frame).
  final double fallbackWidth;

  /// Inner content padding, e.g. inside cards and dialogs.
  final double standardPaddingCoeff;

  /// Page margin, e.g. between a page edge and its content.
  final double screenEdgePaddingCoeff;

  /// Corner radius of cards, sheets and buttons.
  final double cornerRadiusCoeff;

  final double tinyFontCoeff;
  final double smallFontCoeff;
  final double mediumFontCoeff;
  final double bigFontCoeff;
  final double largeFontCoeff;

  /// Minimum readable font sizes so very narrow windows never render 9-11px
  /// text (accessibility and mobile-web readability floor).
  final double minTinyFontSize;
  final double minSmallFontSize;
  final double minMediumFontSize;
  final double minBigFontSize;
  final double minLargeFontSize;

  /// Height of the in-app top bar.
  final double appBarHeightCoeff;

  /// Gap between the top system inset and the in-app top bar.
  final double appBarTopPaddingCoeff;

  /// Height of the in-app bottom navigation bar.
  final double navBarHeightCoeff;

  /// Gap between the in-app bottom navigation bar and the bottom system inset.
  final double navBarBottomPaddingCoeff;

  const AppLayoutConfig({
    this.minWidth = 320.0,
    this.maxWidth = 600.0,
    this.fallbackWidth = 390.0,
    this.standardPaddingCoeff = 0.02,
    this.screenEdgePaddingCoeff = 0.042,
    this.cornerRadiusCoeff = 0.055,
    this.tinyFontCoeff = 0.026,
    this.smallFontCoeff = 0.031,
    this.mediumFontCoeff = 0.036,
    this.bigFontCoeff = 0.045,
    this.largeFontCoeff = 0.056,
    this.minTinyFontSize = 11.0,
    this.minSmallFontSize = 12.0,
    this.minMediumFontSize = 14.0,
    this.minBigFontSize = 16.0,
    this.minLargeFontSize = 20.0,
    this.appBarHeightCoeff = 0.123,
    this.appBarTopPaddingCoeff = 0.005,
    this.navBarHeightCoeff = 0.144,
    this.navBarBottomPaddingCoeff = 0.02,
  });
}
