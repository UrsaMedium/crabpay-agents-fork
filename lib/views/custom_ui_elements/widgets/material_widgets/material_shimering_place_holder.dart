import 'package:material_ui/material_ui.dart';

class MaterialShimeringPlaceHolder extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  final Color? shimeringColor;
  final int? cycleLongevityFactor;
  const MaterialShimeringPlaceHolder({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
    this.shimeringColor,
    this.cycleLongevityFactor,
  });

  @override
  State<MaterialShimeringPlaceHolder> createState() => _MaterialShimeringPlaceHolderState();
}

class _MaterialShimeringPlaceHolderState extends State<MaterialShimeringPlaceHolder> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool? _animationsDisabled;

  int _durationMs() {
    final base = (1400 - widget.height / 2) + (widget.cycleLongevityFactor ?? 0);
    return base.clamp(600, 6000).toInt();
  }

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _durationMs()),
    );
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (_animationsDisabled == disabled) return;
    _animationsDisabled = disabled;
    if (disabled) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant MaterialShimeringPlaceHolder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.height != widget.height || oldWidget.cycleLongevityFactor != widget.cycleLongevityFactor) {
      _controller.duration = Duration(milliseconds: _durationMs());
      if (_animationsDisabled == false) {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _box() {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: .circular(
          widget.cornerRadius ?? (widget.width > widget.height ? widget.height * .1 : widget.width * .1),
        ),
        color: widget.color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return ExcludeSemantics(child: _box());
    }
    final highlight = widget.shimeringColor ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: .12);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  widget.color,
                  highlight,
                  widget.color,
                ],
                stops: const [.3, .6, .7],
                begin: .topCenter,
                end: .bottomCenter,
                transform: _SlidingGradientTransform(
                  slidePercent: _controller.value,
                ),
              ).createShader(bounds),
              child: child,
            );
          },
          child: _box(),
        ),
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      0,
      bounds.height * (slidePercent * 5 - 1.5),
      0,
    );
  }
}
