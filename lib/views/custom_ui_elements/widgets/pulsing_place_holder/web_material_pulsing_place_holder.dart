import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class WebMaterialPulsingPlaceHolder extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  final int? cycleLongevity;
  const WebMaterialPulsingPlaceHolder({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
    this.cycleLongevity,
  });

  @override
  State<WebMaterialPulsingPlaceHolder> createState() => _WebMaterialPulsingPlaceHolderState();
}

class _WebMaterialPulsingPlaceHolderState extends State<WebMaterialPulsingPlaceHolder> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  bool _shouldAnimate = false;

  Duration get _duration => Duration(milliseconds: math.max(100, widget.cycleLongevity ?? 900));

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
    _opacityAnimation = Tween<double>(
      begin: 1,
      end: .6,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInBack));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shouldAnimate = !MediaQuery.disableAnimationsOf(context);
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant WebMaterialPulsingPlaceHolder oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newDuration = _duration;
    if (_controller.duration != newDuration) {
      _controller.duration = newDuration;
      if (_shouldAnimate) {
        _controller.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseBox = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: .circular(
          widget.cornerRadius ?? (widget.width > widget.height ? widget.height * .1 : widget.width * .1),
        ),
        color: widget.color,
      ),
    );
    if (!_shouldAnimate || MediaQuery.disableAnimationsOf(context)) {
      return ExcludeSemantics(child: baseBox);
    }
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: baseBox,
      ),
    );
  }
}
