import 'package:crabpay/views/custom_ui_elements/utilities/ui_utilities.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed dimensions of the flag artwork inside each tap tile.
const double _flagWidth = 42;
const double _flagHeight = 28;
const double _flagRadius = 6;

/// Fixed dimensions of each tap tile, kept above the 48x48 touch target.
const double _tileWidth = 58;
const double _tileHeight = 48;
const double _tileRadius = 8;

/// A two-sided locale toggle that shows the Russian flag on the left and the
/// English flag on the right.
///
/// The currently selected language's flag is painted in full color, while the
/// other flag is drawn in greys. Tapping either side reports the new value
/// through [onChanged], mirroring the contract of Flutter's [Switch].
///
/// [value] is `false` for Russian and `true` for English.
class LanguageSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Optional accessible name announced for the whole control.
  final String? semanticLabel;

  const LanguageSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.appColorScheme;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(_tileRadius + 4),
          border: Border.all(color: colors.outline.withValues(alpha: .35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTile(context, russian: true),
            const SizedBox(width: 4),
            _buildTile(context, russian: false),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, {required bool russian}) {
    final ColorScheme colors = context.appColorScheme;
    final bool selected = russian ? !value : value;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(_tileRadius),
          onTap: () => onChanged(!russian),
          child: Ink(
            width: _tileWidth,
            height: _tileHeight,
            decoration: BoxDecoration(
              color: selected ? colors.primary.withValues(alpha: .14) : Colors.transparent,
              borderRadius: BorderRadius.circular(_tileRadius),
              border: selected
                  ? Border.all(color: colors.primary.withValues(alpha: .6), width: 1.5)
                  : Border.all(color: Colors.transparent, width: 1.5),
            ),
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
