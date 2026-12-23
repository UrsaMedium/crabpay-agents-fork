import 'dart:async';

import 'package:crabpay/views/custom_ui_elements/widgets/description_wrapper/material_description_wrapper.dart';
import 'package:crabpay/views/custom_ui_elements/widgets/description_wrapper/web_material_description_wrapper.dart';
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// Which text style a parsed description block uses.
enum DescriptionBlockKind {
  /// Body copy (`bodyFontSize`).
  paragraph,

  /// `#`/`##`/`###` headings (`headingFontSize`, w600).
  headingLarge,

  /// `####` and deeper headings (`bodyFontSize`, w600).
  headingSmall,
}

/// One display-ready piece of description text inside a single card.
///
/// Blocks are produced once by the driver (never during a build), so the UI can
/// render them with a plain [Text.rich] instead of re-parsing markdown per frame.
class DescriptionBlock {
  const DescriptionBlock({
    required this.spans,
    this.kind = DescriptionBlockKind.paragraph,
  });

  final List<DescriptionSpan> spans;
  final DescriptionBlockKind kind;
}

/// A run of text, optionally an external link or inline code.
class DescriptionSpan {
  const DescriptionSpan(
    this.text, {
    this.url,
    this.isCode = false,
    this.isStrong = false,
    this.isEm = false,
    this.isStrike = false,
  });

  final String text;
  final String? url;
  final bool isCode;
  final bool isStrong;
  final bool isEm;
  final bool isStrike;
}

/// Owns the description logic (parsing the markdown-ish source into display
/// blocks once and launching tapped links in the external browser) and hands
/// the prepared data to the pure [MaterialDescriptionWrapper].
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
  late List<DescriptionBlock> _blocks;

  @override
  void initState() {
    super.initState();
    _blocks = _parseBlocks();
  }

  @override
  void didUpdateWidget(covariant DescriptionWrapperDriver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.description != widget.description || oldWidget.emptyFallback != widget.emptyFallback) {
      _blocks = _parseBlocks();
    }
  }

  List<DescriptionBlock> _parseBlocks() {
    final String trimmed = widget.description.trim();
    if (trimmed.isEmpty) {
      return <DescriptionBlock>[
        DescriptionBlock(spans: <DescriptionSpan>[DescriptionSpan(widget.emptyFallback)]),
      ];
    }
    final List<DescriptionBlock> blocks = <DescriptionBlock>[];
    for (final String chunk in trimmed.split(RegExp(r'\n\s*\n'))) {
      final List<String> lines = chunk
          .split('\n')
          .map((String line) => line.trimRight())
          .where((String line) => line.trim().isNotEmpty)
          .toList();
      if (lines.isEmpty) continue;

      final RegExpMatch? heading = _headingPattern.firstMatch(lines.first);
      if (heading != null) {
        final int level = heading.group(1)!.length;
        blocks.add(
          DescriptionBlock(
            spans: _parseInline(heading.group(2)!.trim()),
            kind: level <= 3 ? DescriptionBlockKind.headingLarge : DescriptionBlockKind.headingSmall,
          ),
        );
        lines.removeAt(0);
        if (lines.isEmpty) continue;
      }

      final String joined = lines.map(_normalizeListLine).join('\n').trim();
      if (joined.isEmpty) continue;
      if (_latexPattern.hasMatch(joined)) {
        blocks.add(
          DescriptionBlock(spans: <DescriptionSpan>[DescriptionSpan(joined)]),
        );
        continue;
      }
      blocks.add(DescriptionBlock(spans: _parseInline(joined)));
    }
    if (blocks.isEmpty) {
      return <DescriptionBlock>[
        DescriptionBlock(spans: <DescriptionSpan>[DescriptionSpan(widget.emptyFallback)]),
      ];
    }
    return blocks;
  }

  static final RegExp _headingPattern = RegExp(r'^(#{1,6})\s+(.*)$');
  static final RegExp _latexPattern = RegExp(r'\$[^$\n]{1,200}\$');
  static final RegExp _bulletPattern = RegExp(r'^[-*+]\s+');
  static final RegExp _quotePattern = RegExp(r'^>\s+');

  String _normalizeListLine(String line) {
    String normalized = line.trimLeft();
    if (_bulletPattern.hasMatch(normalized)) {
      normalized = '• ${normalized.replaceFirst(_bulletPattern, '')}';
    } else if (_quotePattern.hasMatch(normalized)) {
      normalized = normalized.replaceFirst(_quotePattern, '');
    }
    return normalized;
  }

  /// Splits a line into plain/link/code spans, keeping the emphasis styles the
  /// previous markdown renderer applied (strong, emphasis, strikethrough).
  List<DescriptionSpan> _parseInline(
    String text, {
    bool isStrong = false,
    bool isEm = false,
    bool isStrike = false,
  }) {
    final List<DescriptionSpan> spans = <DescriptionSpan>[];
    int index = 0;
    while (index < text.length) {
      _InlineHit? hit;
      for (final _InlineRule rule in _inlineRules) {
        final Match? match = rule.pattern.firstMatch(text.substring(index));
        if (match == null) continue;
        if (hit == null || match.start < hit.start) {
          hit = _InlineHit(rule, match);
        }
      }
      if (hit == null) {
        _addText(spans, text.substring(index), isStrong, isEm, isStrike);
        break;
      }
      if (hit.start > 0) {
        _addText(spans, text.substring(index, index + hit.start), isStrong, isEm, isStrike);
      }
      final Match match = hit.match;
      switch (hit.rule.kind) {
        case _InlineKind.link:
          spans.add(
            DescriptionSpan(
              match.group(1)!,
              url: match.group(2),
              isStrong: isStrong,
              isEm: isEm,
              isStrike: isStrike,
            ),
          );
        case _InlineKind.bareLink:
          final String matched = match.group(0)!;
          final String url = _trimUrl(matched);
          spans.add(
            DescriptionSpan(
              url,
              url: url,
              isStrong: isStrong,
              isEm: isEm,
              isStrike: isStrike,
            ),
          );
          if (url.length < matched.length) {
            _addText(spans, matched.substring(url.length), isStrong, isEm, isStrike);
          }
        case _InlineKind.code:
          spans.add(DescriptionSpan(match.group(1)!, isCode: true));
        case _InlineKind.strong:
          spans.addAll(
            _parseInline(
              (match.group(1) ?? match.group(2))!,
              isStrong: true,
              isEm: isEm,
              isStrike: isStrike,
            ),
          );
        case _InlineKind.em:
          spans.addAll(
            _parseInline(match.group(1)!, isStrong: isStrong, isEm: true, isStrike: isStrike),
          );
        case _InlineKind.strike:
          spans.addAll(
            _parseInline(match.group(1)!, isStrong: isStrong, isEm: isEm, isStrike: true),
          );
      }
      index += match.end;
    }
    if (spans.isEmpty) {
      _addText(spans, text, isStrong, isEm, isStrike);
    }
    return spans;
  }

  void _addText(List<DescriptionSpan> spans, String text, bool isStrong, bool isEm, bool isStrike) {
    if (text.isEmpty) return;
    spans.add(DescriptionSpan(text, isStrong: isStrong, isEm: isEm, isStrike: isStrike));
  }

  String _trimUrl(String url) => url.replaceFirst(RegExp(r'[.,;:!?\)\]\}]+$'), '');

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
    if (kIsWeb) {
      return WebMaterialDescriptionWrapper(
        blocks: _blocks,
        bodyFontSize: widget.bodyFontSize,
        headingFontSize: widget.headingFontSize,
        containerRadius: widget.containerRadius,
        containerPadding: widget.containerPadding,
        paragraphSpacing: widget.paragraphSpacing,
        onTapLink: _onTapLink,
      );
    }
    final materialAndroidView = MaterialDescriptionWrapper(
      blocks: _blocks,
      bodyFontSize: widget.bodyFontSize,
      headingFontSize: widget.headingFontSize,
      containerRadius: widget.containerRadius,
      containerPadding: widget.containerPadding,
      paragraphSpacing: widget.paragraphSpacing,
      onTapLink: _onTapLink,
    );

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // TODO(platform-ui): iOS (Cupertino) UI
      return materialAndroidView;
    }
    // Material Android UI
    return materialAndroidView;
  }
}

enum _InlineKind { link, bareLink, code, strong, em, strike }

class _InlineRule {
  const _InlineRule(this.kind, this.pattern);

  final _InlineKind kind;
  final RegExp pattern;
}

class _InlineHit {
  _InlineHit(this.rule, this.match);

  final _InlineRule rule;
  final Match match;

  /// Match start relative to the scanned substring.
  int get start => match.start;
}

final List<_InlineRule> _inlineRules = <_InlineRule>[
  _InlineRule(
    _InlineKind.link,
    RegExp(r'\[([^\]\n]+)\]\(([^)\s]+)\)'),
  ),
  _InlineRule(
    _InlineKind.bareLink,
    RegExp(r'https?://[^\s<>\[\]]+'),
  ),
  _InlineRule(
    _InlineKind.code,
    RegExp(r'`([^`\n]+)`'),
  ),
  _InlineRule(
    _InlineKind.strong,
    RegExp(r'\*\*([^*\n]+)\*\*|__([^_\n]+)__'),
  ),
  _InlineRule(
    _InlineKind.em,
    RegExp(r'\*([^*\n]+)\*'),
  ),
  _InlineRule(
    _InlineKind.strike,
    RegExp(r'~~([^~\n]+)~~'),
  ),
];
