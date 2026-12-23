import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialSkeletonOrderPlaceHolder extends StatelessWidget {
  final OrdersViewLayout layout;

  const WebMaterialSkeletonOrderPlaceHolder({super.key, required this.layout});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final skeletonColor = colorScheme.surfaceContainerHighest;

    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.only(top: layout.cardTopSpacing),
        child: Card(
          elevation: 4,
          color: colorScheme.surfaceContainerLowest,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(layout.cardCornerRadius),
            side: BorderSide(color: colorScheme.outline.withValues(alpha: .2)),
          ),
          child: Padding(
            padding: layout.cardInnerPadding,
            child: Column(
              spacing: layout.cardSectionSpacing,
              children: [
                Container(
                  margin: EdgeInsets.only(bottom: layout.cardHeaderBottomMargin),
                  padding: layout.cardHeaderPadding,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(layout.cardInnerCornerRadius),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: layout.cardImageSpacing,
                          children: [
                            _SkeletonBar(
                              height: layout.cardTitleFontSize * 1.2,
                              widthFactor: .55,
                              radius: layout.cardThumbnailCornerRadius,
                              color: skeletonColor,
                            ),
                            _SkeletonBar(
                              height: layout.cardMetaFontSize * 1.2,
                              widthFactor: .75,
                              radius: layout.cardThumbnailCornerRadius,
                              color: skeletonColor,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: layout.cardSectionSpacing),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            height: layout.cardMetaFontSize * 1.4,
                            width: layout.cardThumbnailSize * 1.4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(layout.cardThumbnailCornerRadius),
                              color: skeletonColor,
                            ),
                          ),
                          SizedBox(width: layout.cardImageSpacing),
                          Icon(
                            Icons.square_rounded,
                            size: layout.cardIconSize,
                            color: skeletonColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: layout.cardImagesHorizontalMargin),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(layout.cardThumbnailCornerRadius),
                          color: skeletonColor,
                        ),
                        height: layout.cardThumbnailSize,
                        width: layout.cardThumbnailSize * 5.5,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: layout.cardStatsPadding,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _SkeletonStatColumn(
                          layout: layout,
                          labelColor: skeletonColor,
                          valueColor: skeletonColor,
                          valueWidth: layout.cardThumbnailSize * .6,
                        ),
                      ),
                      Expanded(
                        child: _SkeletonStatColumn(
                          layout: layout,
                          labelColor: skeletonColor,
                          valueColor: skeletonColor,
                          valueWidth: layout.cardThumbnailSize * .6,
                        ),
                      ),
                      Expanded(
                        child: _SkeletonStatColumn(
                          layout: layout,
                          labelColor: skeletonColor,
                          valueColor: skeletonColor,
                          valueWidth: layout.cardThumbnailSize * .8,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SkeletonStatColumn extends StatelessWidget {
  final OrdersViewLayout layout;
  final Color labelColor;
  final Color valueColor;
  final double valueWidth;

  const _SkeletonStatColumn({
    required this.layout,
    required this.labelColor,
    required this.valueColor,
    required this.valueWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: layout.cardImageSpacing,
      children: [
        Container(
          height: layout.cardMetaFontSize * 1.2,
          width: layout.cardThumbnailSize * 1.1,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(layout.cardThumbnailCornerRadius),
            color: labelColor,
          ),
        ),
        Container(
          height: layout.cardStatValueFontSize * 1.2,
          width: valueWidth,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(layout.cardThumbnailCornerRadius),
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  final double height;
  final double widthFactor;
  final double radius;
  final Color color;

  const _SkeletonBar({
    required this.height,
    required this.widthFactor,
    required this.radius,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: color,
        ),
      ),
    );
  }
}
