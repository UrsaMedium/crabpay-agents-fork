import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/markdown_style_sheet.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_markdown_latex/flutter_markdown_latex.dart';
import 'package:markdown/markdown.dart' as md;

/// Which text style a parsed description block uses.
enum DescriptionBlockKind {
  /// Body copy (`bodyFontSize`).
  paragraph,

  /// `#`/`##`/`###` headings (`headingFontSize`, w600).
  headingLarge,

  /// `####` and deeper headings (`bodyFontSize`, w600).
  headingSmall,
}

/// One display-ready piece of description text inside a single card.
///
/// Blocks are produced once by the driver (never during a build), so the UI can
/// render them with a plain [Text.rich] instead of re-parsing markdown per frame.
class DescriptionBlock {
  const DescriptionBlock({
    required this.spans,
    this.kind = DescriptionBlockKind.paragraph,
    this.fallbackMarkdown,
  });

  final List<DescriptionSpan> spans;
  final DescriptionBlockKind kind;

  /// Set when the block contains LaTeX math, which is rendered through the
  /// markdown pipeline to keep the equation output identical.
  final String? fallbackMarkdown;
}

/// A run of text, optionally an external link or inline code.
class DescriptionSpan {
  const DescriptionSpan(
    this.text, {
    this.url,
    this.isCode = false,
    this.isStrong = false,
    this.isEm = false,
    this.isStrike = false,
  });

  final String text;
  final String? url;
  final bool isCode;
  final bool isStrong;
  final bool isEm;
  final bool isStrike;
}

/// Renders display-ready [DescriptionBlock]s, each inside its own subtle
/// container. Links are delegated to [onTapLink]; the caller is responsible for
/// opening them. Emojis render natively through Flutter's text stack.
class MaterialDescriptionWrapper extends StatelessWidget {
  /// Non-empty description blocks, already parsed by the driver.
  final List<DescriptionBlock> blocks;

  final double bodyFontSize;
  final double headingFontSize;
  final double containerRadius;
  final EdgeInsets containerPadding;
  final double paragraphSpacing;

  /// Called when a link inside a block is tapped.
  final void Function(String text, String? href, String title) onTapLink;

  const MaterialDescriptionWrapper({
    super.key,
    required this.blocks,
    required this.bodyFontSize,
    required this.headingFontSize,
    required this.containerRadius,
    required this.containerPadding,
    required this.paragraphSpacing,
    required this.onTapLink,
  });

  static final md.ExtensionSet _latexExtensionSet = md.ExtensionSet(
    [...md.ExtensionSet.gitHubFlavored.blockSyntaxes, LatexBlockSyntax()],
    [...md.ExtensionSet.gitHubFlavored.inlineSyntaxes, LatexInlineSyntax()],
  );

  Map<String, MarkdownElementBuilder> _latexBuilders() => {
    'latex': LatexElementBuilder(textStyle: TextStyle(fontSize: bodyFontSize)),
  };

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasLatex = blocks.any((block) => block.fallbackMarkdown != null);
    final MarkdownStyleSheet? latexStyleSheet = hasLatex
        ? appMarkdownStyleSheet(bodyFontSize: bodyFontSize, headingFontSize: headingFontSize)
        : null;
    return Column(
      spacing: paragraphSpacing,
      crossAxisAlignment: .start,
      children: [
        for (final DescriptionBlock block in blocks)
          Container(
            decoration: BoxDecoration(
              color: context.appColorScheme.surfaceContainerHigh,
              borderRadius: .circular(containerRadius),
            ),
            padding: containerPadding,
            child: block.fallbackMarkdown != null
                ? MarkdownBody(
                    data: block.fallbackMarkdown!,
                    styleSheet: latexStyleSheet,
                    builders: _latexBuilders(),
                    extensionSet: _latexExtensionSet,
                    onTapLink: onTapLink,
                  )
                : _DescriptionBlockText(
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

class _DescriptionBlockText extends StatefulWidget {
  const _DescriptionBlockText({
    required this.block,
    required this.baseStyle,
    required this.onTapLink,
  });

  final DescriptionBlock block;
  final TextStyle? baseStyle;
  final void Function(String text, String? href, String title) onTapLink;

  @override
  State<_DescriptionBlockText> createState() => _DescriptionBlockTextState();
}

class _DescriptionBlockTextState extends State<_DescriptionBlockText> {
  /// One recognizer per span (null for non-link spans), kept alive between
  /// rebuilds and disposed with the widget.
  final List<TapGestureRecognizer?> _recognizers = <TapGestureRecognizer?>[];

  @override
  void initState() {
    super.initState();
    _createRecognizers();
  }

  @override
  void didUpdateWidget(covariant _DescriptionBlockText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.block, widget.block) || oldWidget.onTapLink != widget.onTapLink) {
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

  // Mirrors the fallback styles `flutter_markdown` merges over the app style,
  // so the rendered output matches the previous markdown renderer exactly.
  static const TextStyle _strongStyle = TextStyle(fontWeight: FontWeight.bold);
  static const TextStyle _emStyle = TextStyle(fontStyle: FontStyle.italic);
  static const TextStyle _strikeStyle = TextStyle(decoration: TextDecoration.lineThrough);
  static const TextStyle _linkStyle = TextStyle(color: Colors.blue);

  TextStyle? _spanStyle(DescriptionSpan span) {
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
      final TextStyle codeStyle = TextStyle(fontFamily: 'monospace', fontSize: widget.baseStyle?.fontSize);
      style = style?.merge(codeStyle) ?? codeStyle;
    }
    if (span.url != null) {
      style = style?.merge(_linkStyle) ?? _linkStyle;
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
      children.add(
        TextSpan(
          text: span.text,
          recognizer: recognizer,
          style: _spanStyle(span),
        ),
      );
    }
    return Text.rich(TextSpan(style: widget.baseStyle, children: children));
  }
}
