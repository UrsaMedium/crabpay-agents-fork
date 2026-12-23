import 'dart:math' as math;

import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Web Material implementation of the pill-shaped Russian/English locale switch.
///
/// [value] is `false` for Russian and `true` for English. Tapping either half
/// selects that language; keyboard users can toggle with Enter/Space or pick a
/// side with the left/right arrow keys.
class WebMaterialLanguageSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Optional accessible name announced for the whole control.
  final String? semanticLabel;

  /// Width of the visible pill.
  final double width;

  /// Height of the visible pill.
  final double height;

  const WebMaterialLanguageSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.width = 64,
    this.height = 30,
  });

  @override
  State<WebMaterialLanguageSwitch> createState() => _WebMaterialLanguageSwitchState();
}

class _WebMaterialLanguageSwitchState extends State<WebMaterialLanguageSwitch> {
  bool _focused = false;

  double get _radius => widget.height / 2;

  double get _halfWidth => widget.width / 2;

  /// Keep the tappable area at least 48px tall without enlarging the pill.
  double get _hitHeight => math.max(48, widget.height);

  double get _flagHeight => widget.height * 0.467;

  double get _flagWidth => _flagHeight * 1.5;

  double get _flagRadius => widget.height * 0.1;

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      widget.onChanged(!widget.value);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      widget.onChanged(false);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      widget.onChanged(true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.appColorScheme;
    final String? label = widget.semanticLabel;
    final bool hasLabel = label != null && label.isNotEmpty;

    Widget content = Focus(
      onFocusChange: (bool focused) {
        if (_focused != focused) {
          setState(() => _focused = focused);
        }
      },
      onKeyEvent: _onKeyEvent,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHalf(context, russian: true),
                  _buildHalf(context, russian: false),
                ],
              ),
            ),
            if (_focused)
              Positioned(
                left: -2,
                right: -2,
                top: (_hitHeight - (widget.height + 4)) / 2,
                height: widget.height + 4,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(_radius + 2),
                      border: Border.all(color: colors.primary, width: 2),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (hasLabel) {
      content = Tooltip(message: label, child: content);
    }

    return Semantics(
      container: true,
      label: hasLabel ? label : null,
      toggled: widget.value,
      onTap: () => widget.onChanged(!widget.value),
      child: content,
    );
  }

  Widget _buildHalf(BuildContext context, {required bool russian}) {
    final ColorScheme colors = context.appColorScheme;
    final bool selected = russian ? !widget.value : widget.value;
    final Color base = colors.surfaceContainerHigh.withValues(alpha: .6);
    final Color fill = selected ? Color.alphaBlend(colors.primary.withValues(alpha: .16), base) : base;
    final BorderSide side = BorderSide(color: colors.outline.withValues(alpha: .35));

    // Round only the outer corners so both halves join into one capsule.
    final BorderRadius radius = BorderRadius.horizontal(
      left: russian ? Radius.circular(_radius) : Radius.zero,
      right: russian ? Radius.zero : Radius.circular(_radius),
    );
    final Border border = russian ? Border(top: side, bottom: side, left: side) : Border(top: side, bottom: side, right: side);

    return SizedBox(
      width: _halfWidth,
      height: _hitHeight,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: InkWell(
          canRequestFocus: false,
          borderRadius: radius,
          hoverColor: colors.onSurface.withValues(alpha: .06),
          onTap: () => widget.onChanged(!russian),
          child: Center(
            child: Ink(
              width: _halfWidth,
              height: widget.height,
              decoration: BoxDecoration(color: fill, borderRadius: radius, border: border),
              child: Center(
                child: Container(
                  width: _flagWidth,
                  height: _flagHeight,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(_flagRadius)),
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_flagRadius),
                    border: Border.all(color: colors.outline.withValues(alpha: .4)),
                  ),
                  child: CustomPaint(
                    painter: russian ? _WebRussianFlagPainter(active: selected) : _WebUkFlagPainter(active: selected),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Russian tricolor: white, blue and red horizontal bands.
class _WebRussianFlagPainter extends CustomPainter {
  final bool active;

  const _WebRussianFlagPainter({required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final List<Color> bands = active
        ? const [Color(0xFFFFFFFF), Color(0xFF0039A6), Color(0xFFD52B1E)]
        : const [Color(0xFFE8E8E8), Color(0xFFBDBDBD), Color(0xFF8A8A8A)];
    final double bandHeight = size.height / 3;
    final Paint paint = Paint();
    for (int i = 0; i < 3; i++) {
      paint.color = bands[i];
      canvas.drawRect(Rect.fromLTWH(0, bandHeight * i, size.width, bandHeight), paint);
    }
  }

  @override
  bool shouldRepaint(_WebRussianFlagPainter oldDelegate) => oldDelegate.active != active;
}

/// A simplified Union Jack: blue field, white and red saltires, white and red
/// crosses, mirroring the English flag look.
class _WebUkFlagPainter extends CustomPainter {
  final bool active;

  const _WebUkFlagPainter({required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final Color field = active ? const Color(0xFF00247D) : const Color(0xFFBDBDBD);
    final Color white = active ? const Color(0xFFFFFFFF) : const Color(0xFFE8E8E8);
    final Color red = active ? const Color(0xFFCF142B) : const Color(0xFF8A8A8A);
    final double w = size.width;
    final double h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = field);

    // St Andrew's saltire, then St Patrick's narrower red diagonals.
    _drawDiagonal(canvas, size, white, h * 0.30);
    _drawDiagonal(canvas, size, red, h * 0.12);

    // St George's white cross.
    final double whiteBand = h * 0.30;
    canvas.drawRect(Rect.fromLTWH(0, (h - whiteBand) / 2, w, whiteBand), Paint()..color = white);
    canvas.drawRect(Rect.fromLTWH((w - whiteBand) / 2, 0, whiteBand, h), Paint()..color = white);

    // St George's red cross on top.
    final double redBand = h * 0.18;
    canvas.drawRect(Rect.fromLTWH(0, (h - redBand) / 2, w, redBand), Paint()..color = red);
    canvas.drawRect(Rect.fromLTWH((w - redBand) / 2, 0, redBand, h), Paint()..color = red);
  }

  void _drawDiagonal(Canvas canvas, Size size, Color color, double strokeWidth) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_WebUkFlagPainter oldDelegate) => oldDelegate.active != active;
}
