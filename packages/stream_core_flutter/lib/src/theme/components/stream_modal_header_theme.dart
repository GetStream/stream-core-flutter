import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import '../../components/dialog/stream_modal_header.dart';
import '../stream_theme.dart';

part 'stream_modal_header_theme.g.theme.dart';

/// Applies a modal header theme to descendant [StreamModalHeader] widgets.
///
/// Wrap a subtree with [StreamModalHeaderTheme] to override modal header
/// styling. Access the merged theme using
/// [BuildContext.streamModalHeaderTheme].
///
/// A theme around the context passed to [showStreamModalDialog] reaches the
/// header of the dialog it opens, even though the dialog is built on the
/// navigator's overlay.
///
/// {@tool snippet}
///
/// Tighten the headers of the modals opened from a subtree:
///
/// ```dart
/// StreamModalHeaderTheme(
///   data: StreamModalHeaderThemeData(
///     style: StreamModalHeaderStyle(padding: EdgeInsets.all(16)),
///   ),
///   child: child,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamModalHeaderThemeData], which describes the modal header theme.
///  * [StreamModalHeader], the widget affected by this theme.
@experimental
class StreamModalHeaderTheme extends InheritedTheme {
  /// Creates a modal header theme that controls descendant modal headers.
  const StreamModalHeaderTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The modal header theme data for descendant widgets.
  final StreamModalHeaderThemeData data;

  /// Returns the [StreamModalHeaderThemeData] merged from local and global
  /// themes.
  ///
  /// Local values from the nearest [StreamModalHeaderTheme] ancestor take
  /// precedence over global values from [StreamTheme.of].
  static StreamModalHeaderThemeData of(BuildContext context) {
    final localTheme = context.dependOnInheritedWidgetOfExactType<StreamModalHeaderTheme>();
    return StreamTheme.of(context).modalHeaderTheme.merge(localTheme?.data);
  }

  @override
  Widget wrap(BuildContext context, Widget child) {
    return StreamModalHeaderTheme(data: data, child: child);
  }

  @override
  bool updateShouldNotify(StreamModalHeaderTheme oldWidget) => data != oldWidget.data;
}

/// Theme data for customizing [StreamModalHeader] widgets.
///
/// Every modal that draws a [StreamModalHeader], such as [StreamModalDialog],
/// shares it.
///
/// {@tool snippet}
///
/// Customize modal headers globally:
///
/// ```dart
/// StreamTheme(
///   modalHeaderTheme: StreamModalHeaderThemeData(
///     style: StreamModalHeaderStyle(padding: EdgeInsets.all(16)),
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamModalHeaderStyle], the style held here.
///  * [StreamModalHeaderTheme], for overriding the theme in a widget subtree.
///  * [StreamModalHeader], the widget that uses this theme data.
@themeGen
@immutable
@experimental
class StreamModalHeaderThemeData with _$StreamModalHeaderThemeData {
  /// Creates modal header theme data.
  const StreamModalHeaderThemeData({this.style});

  /// The style of the header.
  final StreamModalHeaderStyle? style;

  /// Linearly interpolate between two [StreamModalHeaderThemeData] objects.
  static StreamModalHeaderThemeData? lerp(
    StreamModalHeaderThemeData? a,
    StreamModalHeaderThemeData? b,
    double t,
  ) => _$StreamModalHeaderThemeData.lerp(a, b, t);
}

/// The style of a [StreamModalHeader].
///
/// A property left null falls back to the design system default. The design
/// has a mobile and a web variant: Android and iOS get the mobile defaults,
/// and desktop and the web share the web ones. [padding] and [spacing] differ
/// between the two; set them to use one value on every platform.
///
/// See also:
///
///  * [StreamModalHeaderThemeData.style], which holds this style.
///  * [StreamModalHeader.new], whose `style` overrides it for one header.
@themeGen
@immutable
@experimental
class StreamModalHeaderStyle with _$StreamModalHeaderStyle {
  /// Creates a modal header style with optional overrides.
  const StreamModalHeaderStyle({
    this.padding,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.spacing,
    this.actionsSpacing,
  });

  /// The padding around the header.
  ///
  /// Defaults to [StreamSpacing.md] at the top and sides on Android and iOS,
  /// and to [StreamSpacing.xl] on desktop and the web, with none at the
  /// bottom: the body's top padding is the gap below the header.
  final EdgeInsetsGeometry? padding;

  /// The text style of the title, including its color.
  ///
  /// Defaults to [StreamTextTheme.headingSm] in
  /// [StreamColorScheme.textPrimary].
  final TextStyle? titleTextStyle;

  /// The text style of the subtitle, including its color.
  ///
  /// Defaults to [StreamTextTheme.captionDefault] in
  /// [StreamColorScheme.textSecondary].
  final TextStyle? subtitleTextStyle;

  /// The gap between the header's leading widget, its title and its trailing
  /// widgets.
  ///
  /// Defaults to [StreamSpacing.sm] on Android and iOS, and to
  /// [StreamSpacing.md] on desktop and the web.
  final double? spacing;

  /// The gap between the header's trailing widget and its close button.
  ///
  /// Defaults to [StreamSpacing.xs].
  final double? actionsSpacing;

  /// Linearly interpolate between two [StreamModalHeaderStyle] objects.
  static StreamModalHeaderStyle? lerp(
    StreamModalHeaderStyle? a,
    StreamModalHeaderStyle? b,
    double t,
  ) => _$StreamModalHeaderStyle.lerp(a, b, t);
}
