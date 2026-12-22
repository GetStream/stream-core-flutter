import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import '../stream_theme.dart';

part 'stream_inline_link_theme.g.theme.dart';

/// Applies an inline link theme to descendant [StreamInlineLink] widgets.
///
/// Wrap a subtree with [StreamInlineLinkTheme] to override inline link
/// styling. Access the merged theme using
/// [BuildContext.streamInlineLinkTheme].
///
/// {@tool snippet}
///
/// Use a different color for the links in a subtree:
///
/// ```dart
/// StreamInlineLinkTheme(
///   data: StreamInlineLinkThemeData(
///     textStyle: TextStyle(color: Color(0xFF7A00E6)),
///   ),
///   child: child,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamInlineLinkThemeData], which describes the inline link theme.
///  * [StreamInlineLink], the widget affected by this theme.
class StreamInlineLinkTheme extends InheritedTheme {
  /// Creates an inline link theme that controls descendant inline links.
  const StreamInlineLinkTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The inline link theme data for descendant widgets.
  final StreamInlineLinkThemeData data;

  /// Returns the [StreamInlineLinkThemeData] merged from local and global themes.
  ///
  /// Local values from the nearest [StreamInlineLinkTheme] ancestor take
  /// precedence over global values from [StreamTheme.of].
  static StreamInlineLinkThemeData of(BuildContext context) {
    final localTheme = context.dependOnInheritedWidgetOfExactType<StreamInlineLinkTheme>();
    return StreamTheme.of(context).inlineLinkTheme.merge(localTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamInlineLinkTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamInlineLinkTheme oldWidget) => data != oldWidget.data;
}

/// Theme data for customizing [StreamInlineLink] widgets.
///
/// See also:
///
///  * [StreamInlineLink], the widget that uses this theme data.
///  * [StreamInlineLinkTheme], for overriding the theme in a widget subtree.
@themeGen
@immutable
class StreamInlineLinkThemeData with _$StreamInlineLinkThemeData {
  /// Creates inline link theme data with optional overrides.
  const StreamInlineLinkThemeData({this.textStyle});

  /// The text style of the links, merged over the default.
  ///
  /// Defaults to [StreamTextTheme.captionLinkEmphasis] in [StreamColorScheme.textLink]. A style that sets only some
  /// properties, such as a color, keeps the default for the rest. The links are still underlined while hovered, in
  /// their text color unless the style sets a decoration color, and drawn in [StreamColorScheme.textDisabled] while
  /// disabled.
  final TextStyle? textStyle;

  /// Linearly interpolate between two [StreamInlineLinkThemeData] objects.
  static StreamInlineLinkThemeData? lerp(
    StreamInlineLinkThemeData? a,
    StreamInlineLinkThemeData? b,
    double t,
  ) => _$StreamInlineLinkThemeData.lerp(a, b, t);
}
