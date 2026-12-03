import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/markdown_style_sheet.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_markdown_latex/flutter_markdown_latex.dart';
import 'package:markdown/markdown.dart' as md;

/// Renders a list of markdown paragraph blocks, each inside its own subtle
/// container. Links are delegated to [onTapLink]; the caller is responsible for
/// opening them.
class MaterialDescriptionWrapper extends StatelessWidget {
  /// Non-empty markdown blocks, already split from the raw description.
  final List<String> paragraphs;

  final double bodyFontSize;
  final double headingFontSize;
  final double containerRadius;
  final EdgeInsets containerPadding;
  final double paragraphSpacing;

  /// Called when a link inside a paragraph is tapped.
  final void Function(String text, String? href, String title) onTapLink;

  const MaterialDescriptionWrapper({
    super.key,
    required this.paragraphs,
    required this.bodyFontSize,
    required this.headingFontSize,
    required this.containerRadius,
    required this.containerPadding,
    required this.paragraphSpacing,
    required this.onTapLink,
  });

  @override
  Widget build(BuildContext context) {
    final MarkdownStyleSheet styleSheet = appMarkdownStyleSheet(
      bodyFontSize: bodyFontSize,
      headingFontSize: headingFontSize,
    );
    final TextStyle latexTextStyle = TextStyle(fontSize: bodyFontSize);
    final md.ExtensionSet extensionSet = md.ExtensionSet(
      [...md.ExtensionSet.gitHubFlavored.blockSyntaxes, LatexBlockSyntax()],
      [...md.ExtensionSet.gitHubFlavored.inlineSyntaxes, LatexInlineSyntax()],
    );
    return Column(
      spacing: paragraphSpacing,
      crossAxisAlignment: .start,
      children: [
        for (final String paragraph in paragraphs)
          Container(
            decoration: BoxDecoration(
              color: context.appColorScheme.surfaceContainerHigh,
              borderRadius: .circular(containerRadius),
            ),
            padding: containerPadding,
            child: MarkdownBody(
              data: paragraph,
              styleSheet: styleSheet,
              builders: {'latex': LatexElementBuilder(textStyle: latexTextStyle)},
              extensionSet: extensionSet,
              onTapLink: onTapLink,
            ),
          ),
      ],
    );
  }
}
