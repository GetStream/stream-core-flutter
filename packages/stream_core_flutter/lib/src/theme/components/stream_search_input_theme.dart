import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import '../stream_theme.dart';
import 'stream_text_input_theme.dart';

part 'stream_search_input_theme.g.theme.dart';

/// Applies a search input theme to descendant [StreamSearchInput] widgets.
///
/// Wrap a subtree with [StreamSearchInputTheme] to override search input
/// styling. Access the merged theme using
/// [BuildContext.streamSearchInputTheme].
///
/// {@tool snippet}
///
/// Use square corners for the search inputs in a subtree:
///
/// ```dart
/// StreamSearchInputTheme(
///   data: StreamSearchInputThemeData(
///     style: StreamTextInputStyle(borderRadius: BorderRadius.zero),
///   ),
///   child: child,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamSearchInputThemeData], which describes the search input theme.
///  * [StreamSearchInput], the widget affected by this theme.
class StreamSearchInputTheme extends InheritedTheme {
  /// Creates a search input theme that controls descendant search inputs.
  const StreamSearchInputTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The search input theme data for descendant widgets.
  final StreamSearchInputThemeData data;

  /// Returns the [StreamSearchInputThemeData] merged from local and global themes.
  ///
  /// Local values from the nearest [StreamSearchInputTheme] ancestor take
  /// precedence over global values from [StreamTheme.of].
  static StreamSearchInputThemeData of(BuildContext context) {
    final localTheme = context.dependOnInheritedWidgetOfExactType<StreamSearchInputTheme>();
    return StreamTheme.of(context).searchInputTheme.merge(localTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamSearchInputTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamSearchInputTheme oldWidget) => data != oldWidget.data;
}

/// Theme data for customizing [StreamSearchInput] widgets.
///
/// A property left null falls back to the design system default.
///
/// See also:
///
///  * [StreamSearchInput], the widget that uses this theme data.
///  * [StreamSearchInputTheme], for overriding the theme in a widget subtree.
@themeGen
@immutable
class StreamSearchInputThemeData with _$StreamSearchInputThemeData {
  /// Creates search input theme data with optional overrides.
  const StreamSearchInputThemeData({this.style});

  /// The look of the search input, merged over the default.
  ///
  /// Defaults to fully rounded corners, a minimum height of 48 and [StreamSpacing.md] of padding on both sides of
  /// the text, or before it only while the clear button shows. Other properties come from [StreamTextInputTheme].
  /// A style that sets only some properties keeps the default for the rest. A custom padding with vertical space
  /// adds to the height of the clear button.
  final StreamTextInputStyle? style;

  /// Linearly interpolate between two [StreamSearchInputThemeData] objects.
  static StreamSearchInputThemeData? lerp(
    StreamSearchInputThemeData? a,
    StreamSearchInputThemeData? b,
    double t,
  ) => _$StreamSearchInputThemeData.lerp(a, b, t);
}
