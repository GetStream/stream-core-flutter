import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import '../stream_theme.dart';

part 'stream_list_section_header_theme.g.theme.dart';

/// Applies a list section header theme to descendant [StreamListSectionHeader] widgets.
///
/// Wrap a subtree with [StreamListSectionHeaderTheme] to override list
/// section header styling. Access the merged theme using
/// [BuildContext.streamListSectionHeaderTheme].
///
/// {@tool snippet}
///
/// Give the headers in a subtree a plain background:
///
/// ```dart
/// StreamListSectionHeaderTheme(
///   data: StreamListSectionHeaderThemeData(
///     backgroundColor: Color(0x00000000),
///   ),
///   child: child,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamListSectionHeaderThemeData], which describes the theme.
///  * [StreamListSectionHeader], the widget affected by this theme.
class StreamListSectionHeaderTheme extends InheritedTheme {
  /// Creates a list section header theme that controls descendant headers.
  const StreamListSectionHeaderTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The list section header theme data for descendant widgets.
  final StreamListSectionHeaderThemeData data;

  /// Returns the [StreamListSectionHeaderThemeData] merged from local and global themes.
  ///
  /// Local values from the nearest [StreamListSectionHeaderTheme] ancestor
  /// take precedence over global values from [StreamTheme.of].
  static StreamListSectionHeaderThemeData of(BuildContext context) {
    final localTheme = context.dependOnInheritedWidgetOfExactType<StreamListSectionHeaderTheme>();
    return StreamTheme.of(context).listSectionHeaderTheme.merge(localTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamListSectionHeaderTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamListSectionHeaderTheme oldWidget) => data != oldWidget.data;
}

/// Theme data for customizing [StreamListSectionHeader] widgets.
///
/// A property left null falls back to the design system default.
///
/// See also:
///
///  * [StreamListSectionHeader], the widget that uses this theme data.
///  * [StreamListSectionHeaderTheme], for overriding the theme in a subtree.
@themeGen
@immutable
class StreamListSectionHeaderThemeData with _$StreamListSectionHeaderThemeData {
  /// Creates list section header theme data with optional overrides.
  const StreamListSectionHeaderThemeData({
    this.backgroundColor,
    this.titleTextStyle,
    this.padding,
    this.actionSpacing,
  });

  /// The color behind the header.
  ///
  /// Defaults to [StreamColorScheme.backgroundSurfaceSubtle].
  final Color? backgroundColor;

  /// The text style of the title, merged over the default.
  ///
  /// Defaults to [StreamTextTheme.captionEmphasis] in
  /// [StreamColorScheme.textSecondary]. A style that sets only some
  /// properties, such as a color, keeps the default for the rest.
  final TextStyle? titleTextStyle;

  /// The padding around the title and the action.
  ///
  /// Defaults to [StreamSpacing.md] horizontally and [StreamSpacing.xs]
  /// vertically.
  final EdgeInsetsGeometry? padding;

  /// The gap between the title and the action.
  ///
  /// Defaults to [StreamSpacing.xs].
  final double? actionSpacing;

  /// Linearly interpolate between two [StreamListSectionHeaderThemeData] objects.
  static StreamListSectionHeaderThemeData? lerp(
    StreamListSectionHeaderThemeData? a,
    StreamListSectionHeaderThemeData? b,
    double t,
  ) => _$StreamListSectionHeaderThemeData.lerp(a, b, t);
}
