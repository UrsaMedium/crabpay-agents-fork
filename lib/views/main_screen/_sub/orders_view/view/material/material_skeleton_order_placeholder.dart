import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';

class MaterialSkeletonOrderPlaceHolder extends StatelessWidget {
  final OrdersViewLayout layout;
  const MaterialSkeletonOrderPlaceHolder({super.key, required this.layout});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: layout.cardTopSpacing),
      child: Card(
        elevation: 4,
        color: context.appColorScheme.surfaceContainerLowest,
        margin: .all(0),
        shape: RoundedRectangleBorder(
          borderRadius: .circular(layout.cardCornerRadius),
          side: BorderSide(
            color: context.appColorScheme.outline.withValues(alpha: .2),
          ),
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
                  color: context.appColorScheme.surfaceContainerLow,
                  borderRadius: .circular(layout.cardInnerCornerRadius),
                ),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              'wer 23, qf32 | 23:43',
                              style: TextStyle(
                                fontWeight: .w600,
                                fontSize: layout.cardTitleFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              'Order: eijslo93ie',
                              style: TextStyle(
                                fontSize: layout.cardMetaFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        return IconButton(
                          onPressed: null,
                          icon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: .circular(layout.cardThumbnailCornerRadius),
                                  color: context.appColorScheme.surfaceContainerHighest,
                                ),
                                child: Text(
                                  'Support',
                                  style: TextStyle(
                                    fontSize: layout.cardMetaFontSize,
                                    color: Colors.transparent,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.square_rounded,
                                size: layout.cardIconSize,
                                color: context.appColorScheme.surfaceContainerHighest,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: .start,
                children: [
                  Container(
                    margin: .symmetric(horizontal: layout.cardImagesHorizontalMargin),
                    decoration: BoxDecoration(
                      borderRadius: .circular(layout.cardThumbnailCornerRadius),
                      color: context.appColorScheme.surfaceContainerHighest,
                    ),
                    height: layout.cardThumbnailSize,
                    width: layout.cardThumbnailSize * 5.5,
                  ),
                ],
              ),
              Padding(
                padding: layout.cardStatsPadding,
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              'Delivered',
                              style: TextStyle(
                                fontSize: layout.cardMetaFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              '2',
                              style: TextStyle(
                                fontSize: layout.cardStatValueFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              'Products',
                              style: TextStyle(
                                fontSize: layout.cardMetaFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              '2',
                              style: TextStyle(
                                fontSize: layout.cardStatValueFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              'order PRice',
                              style: TextStyle(
                                fontSize: layout.cardMetaFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                          Container(
                            width: layout.cardThumbnailSize * 0.8,
                            decoration: BoxDecoration(
                              borderRadius: .circular(layout.cardThumbnailCornerRadius),
                              color: context.appColorScheme.surfaceContainerHighest,
                            ),
                            child: Text(
                              '3',
                              style: TextStyle(
                                fontSize: layout.cardStatValueFontSize,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
