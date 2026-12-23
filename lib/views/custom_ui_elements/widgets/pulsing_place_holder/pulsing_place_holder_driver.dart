import 'package:crabpay/views/custom_ui_elements/widgets/pulsing_place_holder/material_pulsing_place_holder.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/pulsing_place_holder/web_material_pulsing_place_holder.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

class PulsingPlaceHolderDriver extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  final int? cycleLongevity;
  const PulsingPlaceHolderDriver({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
    this.cycleLongevity,
  });

  @override
  State<PulsingPlaceHolderDriver> createState() => _PulsingPlaceHolderDriverState();
}

class _PulsingPlaceHolderDriverState extends State<PulsingPlaceHolderDriver> {
  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return WebMaterialPulsingPlaceHolder(
        width: widget.width,
        height: widget.height,
        cornerRadius: widget.cornerRadius,
        color: widget.color,
        cycleLongevity: widget.cycleLongevity,
      );
    }
    final materialAndroidView = MaterialPulsingPlaceHolder(
      width: widget.width,
      height: widget.height,
      cornerRadius: widget.cornerRadius,
      color: widget.color,
      cycleLongevity: widget.cycleLongevity,
    );
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return materialAndroidView;
    }
    return materialAndroidView;
  }
}
