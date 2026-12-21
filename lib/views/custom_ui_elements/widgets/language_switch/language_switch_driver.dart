import 'package:crabpay/views/custom_ui_elements/widgets/language_switch/material_language_switch.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

class LanguageSwitchDriver extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;
  final double width;
  final double height;
  const LanguageSwitchDriver({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.width = 64,
    this.height = 30,
  });

  @override
  State<LanguageSwitchDriver> createState() => _LanguageSwitchDriverState();
}

class _LanguageSwitchDriverState extends State<LanguageSwitchDriver> {
  @override
  Widget build(BuildContext context) {
    final materialAndroidView = MaterialLanguageSwitch(
      value: widget.value,
      onChanged: widget.onChanged,
      semanticLabel: widget.semanticLabel,
      width: widget.width,
      height: widget.height,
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
