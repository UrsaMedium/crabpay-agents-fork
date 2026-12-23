import 'package:material_ui/material_ui.dart';

class WebMaterialStaticPlaceHolder extends StatelessWidget {
  final double width;
  final double height;
  final double? cornerRadius;
  final Color color;
  const WebMaterialStaticPlaceHolder({
    super.key,
    required this.width,
    required this.height,
    this.cornerRadius,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: .circular(
            cornerRadius ?? (width > height ? height * .1 : width * .1),
          ),
          color: color,
        ),
      ),
    );
  }
}
