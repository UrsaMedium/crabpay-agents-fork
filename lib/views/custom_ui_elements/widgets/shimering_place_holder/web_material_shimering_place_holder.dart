import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

class WebMaterialShimeringPlaceHolder extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  final Color? shimeringColor;
  final int? cycleLongevityFactor;
  const WebMaterialShimeringPlaceHolder({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
    this.shimeringColor,
    this.cycleLongevityFactor,
  });

  @override
  State<WebMaterialShimeringPlaceHolder> createState() => _WebMaterialShimeringPlaceHolderState();
}

class _WebMaterialShimeringPlaceHolderState extends State<WebMaterialShimeringPlaceHolder> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _shouldAnimate = false;

  Duration get _duration => Duration(
    milliseconds: math.max(300, (widget.cycleLongevityFactor ?? 1400) - (widget.height / 2).toInt()),
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _shouldAnimate = !MediaQuery.disableAnimationsOf(context);
    if (_shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant WebMaterialShimeringPlaceHolder oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newDuration = _duration;
    if (_controller.duration != newDuration) {
      _controller.duration = newDuration;
      if (_shouldAnimate) {
        _controller.repeat();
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
    final colorScheme = context.appColorScheme;
    final highlightColor =
        widget.shimeringColor ??
        (Theme.of(context).brightness == Brightness.dark ? colorScheme.onSurface : colorScheme.surfaceContainerLowest);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                colors: [widget.color, highlightColor.withValues(alpha: .4), widget.color],
                stops: const [.3, .6, .7],
                begin: .topCenter,
                end: .bottomCenter,
                transform: _WebSlidingGradientTransform(slidePercent: _controller.value),
              ).createShader(bounds),
              child: child,
            );
          },
          child: baseBox,
        ),
      ),
    );
  }
}

class _WebSlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _WebSlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      0,
      bounds.width * (slidePercent * 5 - 1.5),
      0,
    );
  }
}
