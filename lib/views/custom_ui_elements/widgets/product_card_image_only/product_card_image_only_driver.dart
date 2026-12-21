import 'package:crabpay/core/backend/database/general_db/db_inner_circle/data_models/product_model.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/product_card_image_only/material_product_card_image_only.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

class ProductCardImageOnlyDriver extends StatefulWidget {
  final Product product;
  final String tag;
  final double width;
  final double height;
  final double? cornerRadius;
  final double margin;
  const ProductCardImageOnlyDriver({
    super.key,
    required this.product,
    required this.tag,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.margin,
  });

  @override
  State<ProductCardImageOnlyDriver> createState() => _ProductCardImageOnlyDriverState();
}

class _ProductCardImageOnlyDriverState extends State<ProductCardImageOnlyDriver> {
  @override
  Widget build(BuildContext context) {
    final materialAndroidView = MaterialProductCardImageOnly(
      product: widget.product,
      tag: widget.tag,
      width: widget.width,
      height: widget.height,
      cornerRadius: widget.cornerRadius,
      margin: widget.margin,
    );
    if (kIsWeb) {
      // TODO(platform-ui): Material Web UI
      return materialAndroidView;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return materialAndroidView;
    }
    return materialAndroidView;
  }
}
