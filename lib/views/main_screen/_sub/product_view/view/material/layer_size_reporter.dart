import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports its child's laid-out [Size] whenever it changes by more than 0.5px,
/// scheduled post-frame so callers can safely update Cubit state.
class LayerSizeReporter extends SingleChildRenderObjectWidget {
  final ValueChanged<Size> onSizeChanged;

  const LayerSizeReporter({
    super.key,
    required this.onSizeChanged,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderLayerSizeReporter(onSizeChanged);
  }

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) {
    (renderObject as _RenderLayerSizeReporter).onSizeChanged = onSizeChanged;
  }
}

class _RenderLayerSizeReporter extends RenderProxyBox {
  ValueChanged<Size> onSizeChanged;
  Size? _lastReportedSize;

  _RenderLayerSizeReporter(this.onSizeChanged);

  @override
  void performLayout() {
    super.performLayout();
    final Size currentSize = size;
    final Size? previous = _lastReportedSize;
    if (previous != null &&
        (previous.width - currentSize.width).abs() < 0.5 &&
        (previous.height - currentSize.height).abs() < 0.5) {
      return;
    }
    _lastReportedSize = currentSize;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) {
        onSizeChanged(currentSize);
      }
    });
  }
}
