// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'stream_list_section_header_theme.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$StreamListSectionHeaderThemeData {
  bool get canMerge => true;

  static StreamListSectionHeaderThemeData? lerp(
    StreamListSectionHeaderThemeData? a,
    StreamListSectionHeaderThemeData? b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }

    if (a == null) {
      return t == 1.0 ? b : null;
    }

    if (b == null) {
      return t == 0.0 ? a : null;
    }

    return StreamListSectionHeaderThemeData(
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
      titleTextStyle: TextStyle.lerp(a.titleTextStyle, b.titleTextStyle, t),
      padding: EdgeInsetsGeometry.lerp(a.padding, b.padding, t),
      actionSpacing: lerpDouble$(a.actionSpacing, b.actionSpacing, t),
    );
  }

  StreamListSectionHeaderThemeData copyWith({
    Color? backgroundColor,
    TextStyle? titleTextStyle,
    EdgeInsetsGeometry? padding,
    double? actionSpacing,
  }) {
    final _this = (this as StreamListSectionHeaderThemeData);

    return StreamListSectionHeaderThemeData(
      backgroundColor: backgroundColor ?? _this.backgroundColor,
      titleTextStyle: titleTextStyle ?? _this.titleTextStyle,
      padding: padding ?? _this.padding,
      actionSpacing: actionSpacing ?? _this.actionSpacing,
    );
  }

  StreamListSectionHeaderThemeData merge(
    StreamListSectionHeaderThemeData? other,
  ) {
    final _this = (this as StreamListSectionHeaderThemeData);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      backgroundColor: other.backgroundColor,
      titleTextStyle:
          _this.titleTextStyle?.merge(other.titleTextStyle) ??
          other.titleTextStyle,
      padding: other.padding,
      actionSpacing: other.actionSpacing,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    if (other.runtimeType != runtimeType) {
      return false;
    }

    final _this = (this as StreamListSectionHeaderThemeData);
    final _other = (other as StreamListSectionHeaderThemeData);

    return _other.backgroundColor == _this.backgroundColor &&
        _other.titleTextStyle == _this.titleTextStyle &&
        _other.padding == _this.padding &&
        _other.actionSpacing == _this.actionSpacing;
  }

  @override
  int get hashCode {
    final _this = (this as StreamListSectionHeaderThemeData);

    return Object.hash(
      runtimeType,
      _this.backgroundColor,
      _this.titleTextStyle,
      _this.padding,
      _this.actionSpacing,
    );
  }
}
