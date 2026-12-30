import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Renders [text] with [word] highlighted in purple and [opposite] highlighted
/// in teal so learners can spot both opposite words immediately.
class HighlightedOppositeText extends StatelessWidget {
  const HighlightedOppositeText({
    super.key,
    required this.text,
    required this.word,
    required this.opposite,
    this.style,
    this.wordColor = const Color(0xFF6D28D9),
    this.oppositeColor = AppTheme.oppositeAccent,
  });

  final String text;
  final String word;
  final String opposite;
  final TextStyle? style;
  final Color wordColor;
  final Color oppositeColor;

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? DefaultTextStyle.of(context).style;
    final pattern = RegExp(
      '\\b(${RegExp.escape(word)}|${RegExp.escape(opposite)})\\b',
      caseSensitive: false,
    );

    final spans = <InlineSpan>[];
    var lastEnd = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      final matched = match.group(0)!;
      final isWord = matched.toLowerCase() == word.toLowerCase();
      final highlightColor = isWord ? wordColor : oppositeColor;

      spans.add(
        TextSpan(
          text: matched,
          style: baseStyle.copyWith(
            color: highlightColor,
            fontWeight: FontWeight.w800,
            backgroundColor: highlightColor.withValues(alpha: 0.13),
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return Text.rich(
      TextSpan(style: baseStyle, children: spans),
    );
  }
}
