import 'package:flutter/material.dart';

import '../../../theme/stream_theme_extensions.dart';
import '../stream_toolbar.dart';

/// The title and subtitle in the middle of a toolbar.
///
/// Text stays on one line by default and ends in an ellipsis when it doesn't
/// fit. It grows with the user's text size up to 1.34 times, so that a [title]
/// and [subtitle] in the default styles fit in [kStreamToolbarHeight]. Text
/// taller than the toolbar's content area extends into its vertical padding.
///
/// See also:
///
///  * [StreamToolbar], which lays this out between the leading and trailing
///    slots.
class StreamToolbarTitle extends StatelessWidget {
  /// Creates a toolbar title.
  const StreamToolbarTitle({
    super.key,
    this.title,
    this.subtitle,
    required this.titleTextStyle,
    required this.subtitleTextStyle,
  });

  /// The primary content.
  final Widget? title;

  /// Additional content displayed below the [title].
  final Widget? subtitle;

  /// The default text style of [title].
  final TextStyle titleTextStyle;

  /// The default text style of [subtitle].
  final TextStyle subtitleTextStyle;

  static const _maxTextScaleFactor = 1.34;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScaleFactor,
      child: OverflowBox(
        fit: .deferToChild,
        maxHeight: kStreamToolbarHeight,
        child: Column(
          mainAxisSize: .min,
          spacing: context.streamSpacing.xxs,
          children: [
            if (title case final title?) _ToolbarText(style: titleTextStyle, child: title),
            if (subtitle case final subtitle?) _ToolbarText(style: subtitleTextStyle, child: subtitle),
          ],
        ),
      ),
    );
  }
}

class _ToolbarText extends StatelessWidget {
  const _ToolbarText({required this.style, required this.child});

  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      style: style,
      textAlign: .center,
      maxLines: 1,
      overflow: .ellipsis,
      duration: kThemeChangeDuration,
      child: child,
    );
  }
}
