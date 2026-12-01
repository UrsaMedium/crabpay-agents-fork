import 'package:material_ui/material_ui.dart';

/// Wraps a subtree in a [BackdropGroup] that keeps a stable [BackdropKey].
///
/// All `FrostedContainer`s inside render with `BackdropFilter.grouped` and
/// share a single blur pass per frame instead of one pass per surface. The key
/// lives in this widget's `State`, so ordinary parent rebuilds do not create a
/// new group.
class FrostedBackdropGroup extends StatefulWidget {
  final Widget child;
  final BackdropKey? backdropKey;

  const FrostedBackdropGroup({super.key, required this.child, this.backdropKey});

  @override
  State<FrostedBackdropGroup> createState() => _FrostedBackdropGroupState();
}

class _FrostedBackdropGroupState extends State<FrostedBackdropGroup> {
  late final BackdropKey _internalKey = BackdropKey();

  @override
  Widget build(BuildContext context) {
    return BackdropGroup(backdropKey: widget.backdropKey ?? _internalKey, child: widget.child);
  }
}
