import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/core/global_language_driver.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/markdown_style_sheet.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/product_view/driver/product_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_markdown_latex/flutter_markdown_latex.dart';
import 'package:markdown/markdown.dart' as md;

class MaterialProductDescriptionLayer extends StatelessWidget {
  final Function(ScrollNotification) onScrollAction;
  final ProductViewLayout layout;
  final bool isPageReady;
  const MaterialProductDescriptionLayer({
    super.key,
    required this.onScrollAction,
    required this.layout,
    required this.isPageReady,
  });

  @override
  Widget build(BuildContext context) {
    final markdownStyle = appMarkdownStyleSheet(
      bodyFontSize: layout.bodyFontSize,
      headingFontSize: layout.sectionHeaderFontSize,
    );
    final latexTextStyle = TextStyle(fontSize: layout.bodyFontSize);
    final product = context.read<ProductViewCubit>().state.product!;
    final isEn = context.select<GlobalLanguageCubit, bool>((cubit) => cubit.state.isEn);
    final description = isEn ? product.descriptionEng : product.descriptionRu;
    return Container(
      key: context.read<ProductViewCubit>().state.descriptionLayerKey,
      decoration: BoxDecoration(
        color: context.appColorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.only(
          topLeft: .circular(layout.sheetTopRadius),
          topRight: .circular(layout.sheetTopRadius),
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: layout.descriptionPadding,
            child: Column(
              children: [
                Padding(
                  padding: layout.descriptionHeaderPadding,
                  child: Text(
                    product.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.appColorScheme.primaryFixedDim,
                      fontSize: layout.titleFontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isPageReady)
                  Align(
                    alignment: .topLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.heightOf(context) * .5,
                        minHeight: MediaQuery.heightOf(context) * .3,
                      ),
                      child: NotificationListener(
                        onNotification: (ScrollNotification notification) {
                          onScrollAction(notification);
                          return false;
                        },
                        child: SingleChildScrollView(
                          child: Column(
                            spacing: layout.padding,
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                context.l10n.description,
                                style: TextStyle(fontWeight: .bold, fontSize: layout.sectionHeaderFontSize),
                              ),
                              MarkdownBody(
                                selectable: true,
                                styleSheet: markdownStyle,
                                data: description.isEmpty ? context.l10n.somethingWentWrongWithDescription : description,
                                builders: {'latex': LatexElementBuilder(textStyle: latexTextStyle)},
                                extensionSet: md.ExtensionSet(
                                  [LatexBlockSyntax()],
                                  [LatexInlineSyntax()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: SizedBox(
              width: double.infinity,
              height: layout.gradientBarHeight,
              child: CustomPaint(
                painter: FrostedBorderPainter(
                  style: FrostedBorderStyle.gradient(
                    colors: [
                      context.appColorScheme.outline.withValues(alpha: .6),
                      context.appColorScheme.outline.withValues(alpha: .3),
                      Colors.transparent,
                      Colors.transparent,
                    ],
                    width: layout.gradientBorderWidth,
                  ),
                  borderRadius: BorderRadius.circular(layout.sheetTopRadius),
                  outlineColor: context.appColorScheme.outline,
                  config: FrostedEffectScope.maybeOf(context)?.config ?? const FrostedEffectConfig(),
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
