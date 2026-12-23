import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/description_wrapper/description_wrapper_driver.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Renders display-ready [DescriptionBlock]s for Mobile Web, each inside its
/// own subtle container. Links use clearer hover feedback and delegate opening
/// to [onTapLink]; the caller is responsible for launching them.
class WebMaterialDescriptionWrapper extends StatelessWidget {
  /// Non-empty description blocks, already parsed by the driver.
  final List<DescriptionBlock> blocks;

  final double bodyFontSize;
  final double headingFontSize;
  final double containerRadius;
  final EdgeInsets containerPadding;
  final double paragraphSpacing;

  /// Called when a link inside a block is tapped.
  final void Function(String text, String? href, String title) onTapLink;

  const WebMaterialDescriptionWrapper({
    super.key,
    required this.blocks,
    required this.bodyFontSize,
    required this.headingFontSize,
    required this.containerRadius,
    required this.containerPadding,
    required this.paragraphSpacing,
    required this.onTapLink,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: paragraphSpacing,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final DescriptionBlock block in blocks)
          Container(
            decoration: BoxDecoration(
              color: context.appColorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(containerRadius),
            ),
            padding: containerPadding,
            child: _WebDescriptionBlockText(
              key: ObjectKey(block),
              block: block,
              baseStyle: _styleFor(block.kind, textTheme),
              onTapLink: onTapLink,
            ),
          ),
      ],
    );
  }

  TextStyle? _styleFor(DescriptionBlockKind kind, TextTheme textTheme) {
    switch (kind) {
      case DescriptionBlockKind.paragraph:
        return textTheme.bodyMedium?.copyWith(fontSize: bodyFontSize);
      case DescriptionBlockKind.headingLarge:
        return textTheme.headlineSmall?.copyWith(fontSize: headingFontSize, fontWeight: FontWeight.w600);
      case DescriptionBlockKind.headingSmall:
        return textTheme.bodyLarge?.copyWith(fontSize: bodyFontSize, fontWeight: FontWeight.w600);
    }
  }
}

class _WebDescriptionBlockText extends StatefulWidget {
  const _WebDescriptionBlockText({
    super.key,
    required this.block,
    required this.baseStyle,
    required this.onTapLink,
  });

  final DescriptionBlock block;
  final TextStyle? baseStyle;
  final void Function(String text, String? href, String title) onTapLink;

  @override
  State<_WebDescriptionBlockText> createState() => _WebDescriptionBlockTextState();
}

class _WebDescriptionBlockTextState extends State<_WebDescriptionBlockText> {
  /// One recognizer per span (null for non-link spans), kept alive between
  /// rebuilds and disposed with the widget.
  final List<TapGestureRecognizer?> _recognizers = <TapGestureRecognizer?>[];
  int? _hoveredSpanIndex;

  @override
  void initState() {
    super.initState();
    _createRecognizers();
  }

  @override
  void didUpdateWidget(covariant _WebDescriptionBlockText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.block, widget.block) || oldWidget.onTapLink != widget.onTapLink) {
      _hoveredSpanIndex = null;
      _disposeRecognizers();
      _createRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _createRecognizers() {
    _recognizers.clear();
    for (final DescriptionSpan span in widget.block.spans) {
      if (span.url == null) {
        _recognizers.add(null);
        continue;
      }
      final TapGestureRecognizer recognizer = TapGestureRecognizer()..onTap = () => widget.onTapLink(span.text, span.url, '');
      _recognizers.add(recognizer);
    }
  }

  void _disposeRecognizers() {
    for (final TapGestureRecognizer? recognizer in _recognizers) {
      recognizer?.dispose();
    }
    _recognizers.clear();
  }

  void _setHoveredSpan(int index, bool hovered) {
    final int? next = hovered ? index : (_hoveredSpanIndex == index ? null : _hoveredSpanIndex);
    if (next == _hoveredSpanIndex) return;
    setState(() => _hoveredSpanIndex = next);
  }

  static const TextStyle _strongStyle = TextStyle(fontWeight: FontWeight.bold);
  static const TextStyle _emStyle = TextStyle(fontStyle: FontStyle.italic);
  static const TextStyle _strikeStyle = TextStyle(decoration: TextDecoration.lineThrough);

  TextStyle? _spanStyle(BuildContext context, DescriptionSpan span, bool isHovered) {
    TextStyle? style = widget.baseStyle;
    if (span.isStrong) {
      style = style?.merge(_strongStyle) ?? _strongStyle;
    }
    if (span.isEm) {
      style = style?.merge(_emStyle) ?? _emStyle;
    }
    if (span.isStrike) {
      style = style?.merge(_strikeStyle) ?? _strikeStyle;
    }
    if (span.isCode) {
      final ColorScheme colors = context.appColorScheme;
      final TextStyle codeStyle = TextStyle(
        fontFamily: 'monospace',
        fontSize: widget.baseStyle?.fontSize,
        backgroundColor: colors.onSurface.withValues(alpha: 0.08),
      );
      style = style?.merge(codeStyle) ?? codeStyle;
    }
    if (span.url != null) {
      final ColorScheme colors = context.appColorScheme;
      final TextStyle linkStyle = TextStyle(
        color: colors.primary,
        decoration: TextDecoration.underline,
        decorationColor: colors.primary,
        decorationThickness: isHovered ? 2 : 1,
      );
      style = style?.merge(linkStyle) ?? linkStyle;
    }
    return style;
  }

  @override
  Widget build(BuildContext context) {
    final List<DescriptionSpan> spans = widget.block.spans;
    final List<InlineSpan> children = <InlineSpan>[];
    for (int i = 0; i < spans.length; i++) {
      final DescriptionSpan span = spans[i];
      final TapGestureRecognizer? recognizer = i < _recognizers.length ? _recognizers[i] : null;
      final bool isLink = span.url != null;
      final bool isHovered = _hoveredSpanIndex == i;
      children.add(
        TextSpan(
          text: span.text,
          recognizer: recognizer,
          mouseCursor: isLink ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: isLink ? (_) => _setHoveredSpan(i, true) : null,
          onExit: isLink ? (_) => _setHoveredSpan(i, false) : null,
          style: _spanStyle(context, span, isHovered),
        ),
      );
    }
    return Text.rich(TextSpan(style: widget.baseStyle, children: children));
  }
}
