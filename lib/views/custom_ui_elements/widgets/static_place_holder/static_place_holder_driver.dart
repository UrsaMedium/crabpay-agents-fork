import 'package:crabpay/views/custom_ui_elements/widgets/static_place_holder/material_static_place_holder.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/static_place_holder/web_material_static_place_holder.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

class StaticPlaceHolderDriver extends StatefulWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  const StaticPlaceHolderDriver({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
  });

  @override
  State<StaticPlaceHolderDriver> createState() => _StaticPlaceHolderDriverState();
}

class _StaticPlaceHolderDriverState extends State<StaticPlaceHolderDriver> {
  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return WebMaterialStaticPlaceHolder(
        width: widget.width,
        height: widget.height,
        cornerRadius: widget.cornerRadius,
        color: widget.color,
      );
    }
    final materialAndroidView = MaterialStaticPlaceHolder(
      width: widget.width,
      height: widget.height,
      cornerRadius: widget.cornerRadius,
      color: widget.color,
    );
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return materialAndroidView;
    }
    return materialAndroidView;
  }
}
