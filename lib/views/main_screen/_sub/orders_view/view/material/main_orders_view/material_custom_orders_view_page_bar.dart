import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:crabpay/core/global_graphic_driver.dart';
import 'package:crabpay/views/main_screen/_sub/orders_view/driver/cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MaterialCustomOrdersViewPageBar extends StatefulWidget {
  final OrdersViewLayout layout;
  final Function(int) onPageSelected;
  const MaterialCustomOrdersViewPageBar({
    super.key,
    required this.layout,
    required this.onPageSelected,
  });

  @override
  State<MaterialCustomOrdersViewPageBar> createState() => _MaterialCustomOrdersViewPageBarState();
}

class _MaterialCustomOrdersViewPageBarState extends State<MaterialCustomOrdersViewPageBar> {
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _tab0Key = GlobalKey();
  final GlobalKey _tab1Key = GlobalKey();

  Offset? _tab0Position;
  Size? _tab0Size;

  Offset? _tab1Position;
  Size? _tab1Size;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _extractPositions();
    });
    super.initState();
  }

  @override
  void didUpdateWidget(covariant MaterialCustomOrdersViewPageBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.layout != widget.layout) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _extractPositions();
      });
    }
  }

  void _extractPositions() {
    final stackContext = _stackKey.currentContext;
    final tab0Context = _tab0Key.currentContext;
    final tab1Context = _tab1Key.currentContext;

    if (stackContext != null && tab0Context != null && tab1Context != null) {
      final stackRenderBox = stackContext.findRenderObject() as RenderBox;
      final tab0RenderBox = tab0Context.findRenderObject() as RenderBox;
      final tab1RenderBox = tab1Context.findRenderObject() as RenderBox;

      setState(() {
        _tab0Size = tab0RenderBox.size;
        _tab0Position = tab0RenderBox.localToGlobal(
          Offset.zero,
          ancestor: stackRenderBox,
        );

        _tab1Size = tab1RenderBox.size;
        _tab1Position = tab1RenderBox.localToGlobal(
          Offset.zero,
          ancestor: stackRenderBox,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = context.select<OrdersViewCubit, int>(
      (cubit) => cubit.state.page,
    );

    final activePosition = page == 0 ? _tab0Position : _tab1Position;
    final activeSize = page == 0 ? _tab0Size : _tab1Size;

    final highGraphics = context.select<GlobalGraphicBloc, bool>(
      (bloc) => bloc.state.highGraphics,
    );
    return Material(
      borderRadius: .circular(widget.layout.pageBarCornerRadius),
      clipBehavior: .antiAlias,
      color: Colors.transparent,
      child: Stack(
        children: [
          BackdropFilter(
            enabled: highGraphics,
            filter: .blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              height: widget.layout.pageBarHeight,
              decoration: BoxDecoration(
                color: context.appColorScheme.surfaceContainerHigh.withValues(
                  alpha: highGraphics ? .5 : .97,
                ),
              ),
              child: Stack(
                key: _stackKey,
                alignment: .center,
                children: [
                  if (activePosition != null && activeSize != null)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOutCubic,
                      left: activePosition.dx + widget.layout.pageBarIndicatorHorizontalInset,
                      top: activePosition.dy + widget.layout.pageBarIndicatorVerticalInset,
                      width: activeSize.width - widget.layout.pageBarIndicatorHorizontalInset * 2,
                      height: activeSize.height - widget.layout.pageBarIndicatorVerticalInset * 2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.appColorScheme.secondaryContainer.withValues(alpha: .8),
                          borderRadius: .circular(widget.layout.pageBarIndicatorCornerRadius),
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          key: _tab0Key,
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onPageSelected(0),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: widget.layout.pageBarHeight,
                            ),
                            child: Center(
                              child: Text(
                                context.l10n.beingDelivered,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: widget.layout.pageBarFontSize,
                                  color: page == 0 ? context.appColorScheme.primary : context.appColorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          key: _tab1Key,
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onPageSelected(1),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: widget.layout.pageBarHeight,
                            ),
                            child: Center(
                              child: Text(
                                context.l10n.delivered,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: widget.layout.pageBarFontSize,
                                  color: page == 1 ? context.appColorScheme.primary : context.appColorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IgnorePointer(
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
                height: widget.layout.pageBarHeight,
                decoration: BoxDecoration(
                  borderRadius: .circular(widget.layout.pageBarBorderCornerRadius),
                  border: .all(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
