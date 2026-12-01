import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import '../../components/context_menu/stream_adaptive_menu_anchor.dart';
import '../../components/list/stream_list_tile.dart';
import '../stream_theme.dart';
import 'stream_context_menu_anchor_theme.dart';
import 'stream_context_menu_heading_theme.dart';
import 'stream_list_tile_theme.dart';

part 'stream_adaptive_menu_anchor_theme.g.theme.dart';

/// Applies an adaptive menu anchor theme to descendant
/// [StreamAdaptiveMenuAnchor] widgets.
///
/// Wrap a subtree with [StreamAdaptiveMenuAnchorTheme] to override how its
/// menus are presented and how the bottom sheet is styled. Access the merged
/// theme using [BuildContext.streamAdaptiveMenuAnchorTheme].
///
/// The anchored menu's rows and headings are themed through
/// [StreamContextMenuAnchorTheme].
///
/// {@tool snippet}
///
/// Keep the menus inside a panel anchored, even on a phone, while inheriting
/// everything else:
///
/// ```dart
/// StreamAdaptiveMenuAnchorTheme(
///   data: StreamAdaptiveMenuAnchorTheme.of(context).merge(
///     const StreamAdaptiveMenuAnchorThemeData(useSheet: false),
///   ),
///   child: panel,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamAdaptiveMenuAnchorThemeData], which describes the theme.
///  * [StreamAdaptiveMenuAnchor], the widget affected by this theme.
///  * [StreamContextMenuAnchorTheme], which themes the anchored menu's rows
///    and headings.
@experimental
class StreamAdaptiveMenuAnchorTheme extends InheritedTheme {
  /// Creates an adaptive menu anchor theme that controls descendant anchors.
  const StreamAdaptiveMenuAnchorTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The adaptive menu anchor theme data for descendant widgets.
  final StreamAdaptiveMenuAnchorThemeData data;

  /// Returns the [StreamAdaptiveMenuAnchorThemeData] merged from local and
  /// global themes.
  ///
  /// Local values from the nearest [StreamAdaptiveMenuAnchorTheme] ancestor
  /// take precedence over global values from [StreamTheme.of].
  static StreamAdaptiveMenuAnchorThemeData of(BuildContext context) {
    final localTheme = context.dependOnInheritedWidgetOfExactType<StreamAdaptiveMenuAnchorTheme>();
    return StreamTheme.of(context).adaptiveMenuAnchorTheme.merge(localTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamAdaptiveMenuAnchorTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamAdaptiveMenuAnchorTheme oldWidget) => data != oldWidget.data;
}

/// Theme data for customizing [StreamAdaptiveMenuAnchor] widgets.
///
/// {@tool snippet}
///
/// Present every menu as an anchored menu, whatever the platform:
///
/// ```dart
/// StreamTheme(
///   adaptiveMenuAnchorTheme: StreamAdaptiveMenuAnchorThemeData(
///     useSheet: false,
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamAdaptiveMenuAnchorTheme], for overriding the theme in a subtree.
///  * [StreamAdaptiveMenuAnchor], the widget that uses this theme data.
@themeGen
@immutable
@experimental
class StreamAdaptiveMenuAnchorThemeData with _$StreamAdaptiveMenuAnchorThemeData {
  /// Creates adaptive menu anchor theme data with optional overrides.
  const StreamAdaptiveMenuAnchorThemeData({this.style, this.useSheet});

  /// The visual style of the menu.
  final StreamAdaptiveMenuAnchorStyle? style;

  /// Whether the menus present a bottom sheet instead of an anchored menu.
  ///
  /// If null, defaults to the sheet on Android and iOS and the anchored menu on
  /// desktop and the web. [StreamAdaptiveMenuAnchorProps.useSheet] wins over
  /// this.
  final bool? useSheet;

  /// Linearly interpolate between two [StreamAdaptiveMenuAnchorThemeData]
  /// objects.
  static StreamAdaptiveMenuAnchorThemeData? lerp(
    StreamAdaptiveMenuAnchorThemeData? a,
    StreamAdaptiveMenuAnchorThemeData? b,
    double t,
  ) => _$StreamAdaptiveMenuAnchorThemeData.lerp(a, b, t);
}

/// The visual style of a [StreamAdaptiveMenuAnchor].
///
/// The `menu` fields style the anchored menu, and the `sheet` fields style the
/// bottom sheet. The anchored menu's rows and headings are themed through
/// [StreamContextMenuAnchorThemeData.actionStyle] and
/// [StreamContextMenuAnchorThemeData.headingStyle].
@themeGen
@immutable
@experimental
class StreamAdaptiveMenuAnchorStyle with _$StreamAdaptiveMenuAnchorStyle {
  /// Creates a style for [StreamAdaptiveMenuAnchor].
  const StreamAdaptiveMenuAnchorStyle({
    this.menuGap,
    this.sheetTileStyle,
    this.sheetHeadingStyle,
    this.sheetPadding,
  });

  /// The gap between the anchored menu and its anchor, on the side
  /// [StreamAdaptiveMenuAnchorProps.direction] names.
  ///
  /// Ignored when [StreamAdaptiveMenuAnchorProps.alignmentOffset] is given.
  /// If null, defaults to [StreamSpacing.xs].
  final double? menuGap;

  /// The style of the bottom sheet's rows.
  ///
  /// Merged over the app's list tile theme. Its padding defaults to
  /// [StreamSpacing.sm] horizontally and [StreamSpacing.xxs] vertically.
  final StreamListTileThemeData? sheetTileStyle;

  /// The style of the bottom sheet's section headings.
  ///
  /// If null, a heading is inset horizontally as much as the
  /// [StreamListTile]s under it.
  final StreamContextMenuHeadingStyle? sheetHeadingStyle;

  /// The padding around every row, heading and content of the bottom sheet.
  ///
  /// If null, defaults to [StreamSpacing.xxs] horizontally.
  final EdgeInsetsGeometry? sheetPadding;

  /// Linearly interpolate between two [StreamAdaptiveMenuAnchorStyle] objects.
  static StreamAdaptiveMenuAnchorStyle? lerp(
    StreamAdaptiveMenuAnchorStyle? a,
    StreamAdaptiveMenuAnchorStyle? b,
    double t,
  ) => _$StreamAdaptiveMenuAnchorStyle.lerp(a, b, t);
}
