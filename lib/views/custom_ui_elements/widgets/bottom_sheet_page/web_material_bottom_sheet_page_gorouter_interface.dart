import 'package:crabpay/views/custom_ui_elements/utilities/app_layout_engine/app_layout.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialBottomSheetPage<T> extends Page<T> {
  final Widget child;
  final bool showDragHandle;
  final bool useSafeArea;
  final bool isScrollControlled;
  final Color? backgroundColor;

  const WebMaterialBottomSheetPage({
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    super.canPop,
    super.onPopInvoked,
    required this.child,
    this.showDragHandle = false,
    this.useSafeArea = false,
    this.isScrollControlled = true,
    this.backgroundColor,
  });

  @override
  Route<T> createRoute(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final barrierLabel = localizations.modalBarrierDismissLabel;
    final maxSheetWidth = const AppLayoutConfig().maxWidth;
    final resolvedBackgroundColor = backgroundColor ?? Colors.transparent;
    return ModalBottomSheetRoute<T>(
      settings: this,
      isScrollControlled: isScrollControlled,
      showDragHandle: showDragHandle,
      useSafeArea: useSafeArea,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: resolvedBackgroundColor,
      elevation: backgroundColor == null ? 0.0 : null,
      barrierLabel: barrierLabel,
      barrierOnTapHint: barrierLabel,
      constraints: BoxConstraints(maxWidth: maxSheetWidth),
      builder: (context) => _WebMaterialBottomSheetContainer(
        isScrollControlled: isScrollControlled,
        child: child,
      ),
    );
  }
}

class _WebMaterialBottomSheetContainer extends StatelessWidget {
  const _WebMaterialBottomSheetContainer({required this.child, required this.isScrollControlled});

  final Widget child;
  final bool isScrollControlled;

  static const double _minTopBarrierClearance = 48.0;
  static const double _minSheetSpaceForClearance = 240.0;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (!isScrollControlled || !constraints.hasBoundedHeight) {
              return child;
            }
            final availableHeight = constraints.maxHeight;
            if (availableHeight <= _minSheetSpaceForClearance) {
              return child;
            }
            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: availableHeight - _minTopBarrierClearance),
              child: child,
            );
          },
        ),
      ),
    );
  }
}
