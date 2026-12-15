import 'package:crabpay/views/custom_ui_elements/utilities/hero_flight_observer.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/material_frosted_effect_engine/material_frosted_effect_engine.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

const String kSupportBannerHeroTag = 'support_banner_header';
const Duration kSupportBannerRevealDuration = Duration(milliseconds: 565);
const Offset kSupportBannerRevealSlideBegin = Offset(0, 0.16);

Widget buildSupportBannerHeroShuttle({
  required BuildContext flightContext,
  required double cornerRadius,
}) {
  return IgnorePointer(
    child: FrostedContainer(
      borderRadius: BorderRadius.circular(cornerRadius),
      color: flightContext.appColorScheme.surfaceContainer,
    ),
  );
}

class SupportBannerHero extends StatefulWidget {
  final double cornerRadius;
  final Widget content;
  final Widget Function(BuildContext context, Widget content) containerBuilder;
  final bool revealOnInitialMount;
  final Duration revealDuration;
  final Offset slideBegin;

  const SupportBannerHero({
    super.key,
    required this.cornerRadius,
    required this.content,
    required this.containerBuilder,
    this.revealOnInitialMount = false,
    this.revealDuration = kSupportBannerRevealDuration,
    this.slideBegin = kSupportBannerRevealSlideBegin,
  });

  @override
  State<SupportBannerHero> createState() => _SupportBannerHeroState();
}

class _SupportBannerHeroState extends State<SupportBannerHero> with SingleTickerProviderStateMixin {
  late final AnimationController _revealController;
  late final CurvedAnimation _curvedAnimation;
  late Animation<Offset> _slideAnimation;
  Animation<double>? _routeAnimation;
  bool _isHeroInFlight = false;
  bool _initialRevealTriggered = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: widget.revealDuration,
      value: widget.revealOnInitialMount ? 0.0 : 1.0,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: widget.slideBegin,
      end: Offset.zero,
    ).animate(_curvedAnimation);
  }

  @override
  void didUpdateWidget(covariant SupportBannerHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revealDuration != widget.revealDuration) {
      _revealController.duration = widget.revealDuration;
    }
    if (oldWidget.slideBegin != widget.slideBegin) {
      _slideAnimation = Tween<Offset>(
        begin: widget.slideBegin,
        end: Offset.zero,
      ).animate(_curvedAnimation);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.revealOnInitialMount || _initialRevealTriggered) return;

    final routeAnimation = ModalRoute.of(context)?.animation;
    if (_routeAnimation == routeAnimation) return;

    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _routeAnimation = routeAnimation;

    if (routeAnimation == null || routeAnimation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isHeroInFlight || _initialRevealTriggered) return;
        _startReveal();
      });
    } else {
      routeAnimation.addStatusListener(_handleRouteAnimationStatus);
    }
  }

  void _handleRouteAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    if (!mounted || _isHeroInFlight || _initialRevealTriggered) return;
    _startReveal();
  }

  void _onHeroFlightStarted() {
    _isHeroInFlight = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isHeroInFlight) return;
      _revealController.value = 0.0;
    });
  }

  void _onHeroFlightEnded() {
    _isHeroInFlight = false;
    if (!mounted) return;
    _startReveal();
  }

  void _startReveal() {
    _initialRevealTriggered = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _revealController.value = 1.0;
      return;
    }
    _revealController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _curvedAnimation.dispose();
    _revealController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: kSupportBannerHeroTag,
      flightShuttleBuilder: (flightContext, animation, flightDirection, fromHeroContext, toHeroContext) {
        return HeroFlightObserver(
          onFlightStarted: _onHeroFlightStarted,
          onFlightEnded: _onHeroFlightEnded,
          child: buildSupportBannerHeroShuttle(
            flightContext: flightContext,
            cornerRadius: widget.cornerRadius,
          ),
        );
      },
      child: widget.containerBuilder(
        context,
        FadeTransition(
          opacity: _curvedAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: widget.content,
          ),
        ),
      ),
    );
  }
}
