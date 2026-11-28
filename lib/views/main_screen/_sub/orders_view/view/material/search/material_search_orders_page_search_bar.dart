import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/core/utilities.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialSearchOrdersPageSearchBar extends StatelessWidget {
  final OrdersViewLayout layout;
  final VoidCallback onSearchBarPressed;
  const MaterialSearchOrdersPageSearchBar({
    super.key,
    required this.layout,
    required this.onSearchBarPressed,
  });

  String _formattedDate(DateTime? date) {
    if (date == null) {
      return '';
    }
    final String converted = dateConversion(date.toString());
    return converted.length <= 12 ? converted : converted.substring(0, 12);
  }

  @override
  Widget build(BuildContext context) {
    final highGraphics = context.select<GlobalGraphicBloc, bool>(
      (bloc) => bloc.state.highGraphics,
    );
    return Material(
      borderRadius: .circular(layout.searchBarCornerRadius),
      clipBehavior: .antiAlias,
      color: Colors.transparent,
      child: Stack(
        children: [
          BackdropFilter(
            enabled: highGraphics,
            filter: .blur(sigmaX: 12, sigmaY: 12),
            child: GestureDetector(
              onTap: onSearchBarPressed,
              child: Container(
                constraints: BoxConstraints(minHeight: layout.searchBarMinHeight),
                padding: layout.searchBarPadding,
                decoration: BoxDecoration(
                  color: context.appColorScheme.surfaceContainerHigh.withValues(
                    alpha: highGraphics ? .5 : .97,
                  ),
                ),
                child: Column(
                  spacing: layout.searchBarSpacing,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.tapHereToPickDates,
                      style: TextStyle(
                        color: context.appColorScheme.primary,
                        fontWeight: .bold,
                        fontSize: layout.searchBarTitleFontSize,
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        final fromDate = context.select<OrdersViewCubit, DateTime?>(
                          (cubit) => cubit.state.fromDate,
                        );
                        final toDate = context.select<OrdersViewCubit, DateTime?>(
                          (cubit) => cubit.state.toDate,
                        );
                        return Row(
                          mainAxisAlignment: .spaceAround,
                          children: [
                            Flexible(
                              child: Text(
                                '${context.l10n.from_date}: ${_formattedDate(fromDate)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.appColorScheme.onSurface,
                                  fontSize: layout.searchBarDateFontSize,
                                ),
                              ),
                            ),
                            Flexible(
                              child: Text(
                                '${context.l10n.to_date}: ${_formattedDate(toDate)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.appColorScheme.onSurface,
                                  fontSize: layout.searchBarDateFontSize,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: .topCenter,
                  end: .bottomCenter,
                  colors: [
                    context.appColorScheme.outline.withValues(alpha: .2),
                    context.appColorScheme.outline.withValues(alpha: .1),
                    Colors.transparent,
                    Colors.transparent,
                    context.appColorScheme.outline.withValues(alpha: .1),
                  ],
                ).createShader(bounds),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: .circular(layout.searchBarCornerRadius),
                    border: .all(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
