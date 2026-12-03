import 'dart:async';

import 'package:crabpay/views/custom_ui_elements/widgets/material_widgets/material_description_wrapper.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Owns the description logic (splitting the markdown into paragraph blocks and
/// launching tapped links in the external browser) and hands the prepared data
/// to the pure [MaterialDescriptionWrapper].
///
/// Layout values are injected by the caller, so this stays free of any widget
/// layout/bloc wiring.
class DescriptionWrapperDriver extends StatefulWidget {
  /// Resolved markdown description (EN or RU).
  final String description;

  /// Shown when [description] is empty.
  final String emptyFallback;

  final double bodyFontSize;
  final double headingFontSize;
  final double containerRadius;
  final EdgeInsets containerPadding;
  final double paragraphSpacing;

  const DescriptionWrapperDriver({
    super.key,
    required this.description,
    required this.emptyFallback,
    required this.bodyFontSize,
    required this.headingFontSize,
    required this.containerRadius,
    required this.containerPadding,
    required this.paragraphSpacing,
  });

  @override
  State<DescriptionWrapperDriver> createState() => _DescriptionWrapperDriverState();
}

class _DescriptionWrapperDriverState extends State<DescriptionWrapperDriver> {
  late List<String> _paragraphs;

  @override
  void initState() {
    super.initState();
    _paragraphs = _chopParagraphs();
  }

  @override
  void didUpdateWidget(covariant DescriptionWrapperDriver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.description != widget.description || oldWidget.emptyFallback != widget.emptyFallback) {
      _paragraphs = _chopParagraphs();
    }
  }

  List<String> _chopParagraphs() {
    final String trimmed = widget.description.trim();
    if (trimmed.isEmpty) {
      return <String>[widget.emptyFallback];
    }
    final List<String> blocks = trimmed
        .split(RegExp(r'\n\s*\n'))
        .map((String block) => block.trim())
        .where((String block) => block.isNotEmpty)
        .toList();
    return blocks.isEmpty ? <String>[widget.emptyFallback] : blocks;
  }

  void _onTapLink(String text, String? href, String title) {
    if (href == null || href.trim().isEmpty) {
      return;
    }
    final String trimmedHref = href.trim();
    var uri = Uri.tryParse(trimmedHref);
    if (uri == null) {
      return;
    }
    if (!uri.hasScheme) {
      uri = Uri.tryParse('https://$trimmedHref');
      if (uri == null) {
        return;
      }
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return;
    }
    unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialDescriptionWrapper(
      paragraphs: _paragraphs,
      bodyFontSize: widget.bodyFontSize,
      headingFontSize: widget.headingFontSize,
      containerRadius: widget.containerRadius,
      containerPadding: widget.containerPadding,
      paragraphSpacing: widget.paragraphSpacing,
      onTapLink: _onTapLink,
    );
  }
}
