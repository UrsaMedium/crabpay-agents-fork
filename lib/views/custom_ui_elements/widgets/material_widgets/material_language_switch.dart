import 'dart:math' as math;

import 'package:crabpay/core/extensions/l10n_extension.dart';
import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// A pill-shaped locale toggle that shows the Russian flag on the left and the
/// English flag on the right.
///
/// The currently selected language's flag is painted in full color with a
/// tinted half, while the other flag is drawn in greys. Tapping either half
/// reports the new value through [onChanged], mirroring Flutter's [Switch].
///
/// [value] is `false` for Russian and `true` for English. The visible pill is
/// sized by [width] and [height]; all inner flag metrics are derived from them.
class LanguageSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Optional accessible name announced for the whole control.
  final String? semanticLabel;

  /// Width of the visible pill.
  final double width;

  /// Height of the visible pill.
  final double height;

  const LanguageSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.width = 64,
    this.height = 30,
  });

  /// The pill is always a capsule, so its corners use half the height.
  double get _radius => height / 2;

  /// Visible half width; the drawn capsule stays sized by [width].
  double get _visibleHalfWidth => width / 2;

  /// Each half's hit target is at least 48px wide without widening the pill.
  double get _halfHitWidth => math.max(48.0, width / 2);

  /// Keep the tappable area at least 48px tall without enlarging the pill.
  double get _hitHeight => math.max(48, height);

  double get _flagHeight => height * 0.467;

  double get _flagWidth => _flagHeight * 1.5;

  double get _flagRadius => height * 0.1;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHalf(context, russian: true),
            _buildHalf(context, russian: false),
          ],
        ),
      ),
    );
  }

  Widget _buildHalf(BuildContext context, {required bool russian}) {
    final ColorScheme colors = context.appColorScheme;
    final bool selected = russian ? !value : value;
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
      width: _halfHitWidth,
      height: _hitHeight,
      child: Semantics(
        button: true,
        selected: selected,
        label: russian ? context.l10n.languageRussian : context.l10n.languageEnglish,
        child: InkWell(
          borderRadius: radius,
          mouseCursor: SystemMouseCursors.click,
          onTap: () => onChanged(!russian),
          child: Align(
            alignment: russian ? Alignment.centerRight : Alignment.centerLeft,
            child: Ink(
              width: _visibleHalfWidth,
              height: height,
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
                    painter: russian ? _RussianFlagPainter(active: selected) : _UkFlagPainter(active: selected),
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
class _RussianFlagPainter extends CustomPainter {
  final bool active;

  const _RussianFlagPainter({required this.active});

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
  bool shouldRepaint(_RussianFlagPainter oldDelegate) => oldDelegate.active != active;
}

/// A simplified Union Jack: blue field, white and red saltires, white and red
/// crosses, mirroring the English flag look.
class _UkFlagPainter extends CustomPainter {
  final bool active;

  const _UkFlagPainter({required this.active});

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
  bool shouldRepaint(_UkFlagPainter oldDelegate) => oldDelegate.active != active;
}
