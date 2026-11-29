import 'package:flutter/widgets.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

/// Builds a [MarkdownStyleSheet] whose font sizes scale with the app layout,
/// instead of the fixed Material `textTheme` defaults.
///
/// Pure function so any screen (storefront or admin) can reuse it; callers
/// pass sizes already derived from `AppLayoutState`.
MarkdownStyleSheet appMarkdownStyleSheet({
  required double bodyFontSize,
  required double headingFontSize,
}) {
  return MarkdownStyleSheet(
    p: TextStyle(fontSize: bodyFontSize),
    h1: TextStyle(fontSize: headingFontSize, fontWeight: FontWeight.w600),
    h2: TextStyle(fontSize: headingFontSize, fontWeight: FontWeight.w600),
    h3: TextStyle(fontSize: headingFontSize, fontWeight: FontWeight.w600),
    h4: TextStyle(fontSize: bodyFontSize, fontWeight: FontWeight.w600),
    h5: TextStyle(fontSize: bodyFontSize, fontWeight: FontWeight.w600),
    h6: TextStyle(fontSize: bodyFontSize, fontWeight: FontWeight.w600),
    code: TextStyle(fontSize: bodyFontSize, fontFamily: 'monospace'),
    blockquote: TextStyle(fontSize: bodyFontSize),
    listBullet: TextStyle(fontSize: bodyFontSize),
    checkbox: TextStyle(fontSize: bodyFontSize),
    tableBody: TextStyle(fontSize: bodyFontSize),
  );
}
