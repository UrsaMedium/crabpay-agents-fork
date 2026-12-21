import 'package:material_ui/material_ui.dart';

class MaterialPulsingPlaceHolder extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  final int? cycleLongevity;
  const MaterialPulsingPlaceHolder({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
    this.cycleLongevity,
  });

  @override
  State<MaterialPulsingPlaceHolder> createState() => _MaterialPulsingPlaceHolderState();
}

class _MaterialPulsingPlaceHolderState extends State<MaterialPulsingPlaceHolder> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityImage;
  bool? _animationsDisabled;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.cycleLongevity ?? 900),
    );

    _opacityImage = Tween<double>(
      begin: 1,
      end: .6,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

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
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant MaterialPulsingPlaceHolder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cycleLongevity != widget.cycleLongevity) {
      _controller.duration = Duration(milliseconds: widget.cycleLongevity ?? 900);
      if (_animationsDisabled == false) {
        _controller.repeat(reverse: true);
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
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: FadeTransition(
          opacity: _opacityImage,
          child: _box(),
        ),
      ),
    );
  }
}
