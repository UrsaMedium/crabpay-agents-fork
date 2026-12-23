import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/material_shimering_place_holder.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/shimering_place_holder/web_material_shimering_place_holder.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

class ShimeringPlaceHolderDriver extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  final Color? shimeringColor;
  final int? cycleLongevityFactor;
  const ShimeringPlaceHolderDriver({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
    this.shimeringColor,
    this.cycleLongevityFactor,
  });

  @override
  State<ShimeringPlaceHolderDriver> createState() => _ShimeringPlaceHolderDriverState();
}

class _ShimeringPlaceHolderDriverState extends State<ShimeringPlaceHolderDriver> {
  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return WebMaterialShimeringPlaceHolder(
        width: widget.width,
        height: widget.height,
        cornerRadius: widget.cornerRadius,
        color: widget.color,
        shimeringColor: widget.shimeringColor,
        cycleLongevityFactor: widget.cycleLongevityFactor,
      );
    }
    final materialAndroidView = MaterialShimeringPlaceHolder(
      width: widget.width,
      height: widget.height,
      cornerRadius: widget.cornerRadius,
      color: widget.color,
      shimeringColor: widget.shimeringColor,
      cycleLongevityFactor: widget.cycleLongevityFactor,
    );
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return materialAndroidView;
    }
    return materialAndroidView;
  }
}
