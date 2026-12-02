// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'stream_modal_header_theme.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$StreamModalHeaderThemeData {
  bool get canMerge => true;

  static StreamModalHeaderThemeData? lerp(
    StreamModalHeaderThemeData? a,
    StreamModalHeaderThemeData? b,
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

    return StreamModalHeaderThemeData(
      style: StreamModalHeaderStyle.lerp(a.style, b.style, t),
    );
  }

  StreamModalHeaderThemeData copyWith({StreamModalHeaderStyle? style}) {
    final _this = (this as StreamModalHeaderThemeData);

    return StreamModalHeaderThemeData(style: style ?? _this.style);
  }

  StreamModalHeaderThemeData merge(StreamModalHeaderThemeData? other) {
    final _this = (this as StreamModalHeaderThemeData);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(style: _this.style?.merge(other.style) ?? other.style);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    if (other.runtimeType != runtimeType) {
      return false;
    }

    final _this = (this as StreamModalHeaderThemeData);
    final _other = (other as StreamModalHeaderThemeData);

    return _other.style == _this.style;
  }

  @override
  int get hashCode {
    final _this = (this as StreamModalHeaderThemeData);

    return Object.hash(runtimeType, _this.style);
  }
}

mixin _$StreamModalHeaderStyle {
  bool get canMerge => true;

  static StreamModalHeaderStyle? lerp(
    StreamModalHeaderStyle? a,
    StreamModalHeaderStyle? b,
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

    return StreamModalHeaderStyle(
      padding: EdgeInsetsGeometry.lerp(a.padding, b.padding, t),
      titleTextStyle: TextStyle.lerp(a.titleTextStyle, b.titleTextStyle, t),
      subtitleTextStyle: TextStyle.lerp(
        a.subtitleTextStyle,
        b.subtitleTextStyle,
        t,
      ),
      spacing: lerpDouble$(a.spacing, b.spacing, t),
      actionsSpacing: lerpDouble$(a.actionsSpacing, b.actionsSpacing, t),
    );
  }

  StreamModalHeaderStyle copyWith({
    EdgeInsetsGeometry? padding,
    TextStyle? titleTextStyle,
    TextStyle? subtitleTextStyle,
    double? spacing,
    double? actionsSpacing,
  }) {
    final _this = (this as StreamModalHeaderStyle);

    return StreamModalHeaderStyle(
      padding: padding ?? _this.padding,
      titleTextStyle: titleTextStyle ?? _this.titleTextStyle,
      subtitleTextStyle: subtitleTextStyle ?? _this.subtitleTextStyle,
      spacing: spacing ?? _this.spacing,
      actionsSpacing: actionsSpacing ?? _this.actionsSpacing,
    );
  }

  StreamModalHeaderStyle merge(StreamModalHeaderStyle? other) {
    final _this = (this as StreamModalHeaderStyle);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      padding: other.padding,
      titleTextStyle:
          _this.titleTextStyle?.merge(other.titleTextStyle) ??
          other.titleTextStyle,
      subtitleTextStyle:
          _this.subtitleTextStyle?.merge(other.subtitleTextStyle) ??
          other.subtitleTextStyle,
      spacing: other.spacing,
      actionsSpacing: other.actionsSpacing,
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

    final _this = (this as StreamModalHeaderStyle);
    final _other = (other as StreamModalHeaderStyle);

    return _other.padding == _this.padding &&
        _other.titleTextStyle == _this.titleTextStyle &&
        _other.subtitleTextStyle == _this.subtitleTextStyle &&
        _other.spacing == _this.spacing &&
        _other.actionsSpacing == _this.actionsSpacing;
  }

  @override
  int get hashCode {
    final _this = (this as StreamModalHeaderStyle);

    return Object.hash(
      runtimeType,
      _this.padding,
      _this.titleTextStyle,
      _this.subtitleTextStyle,
      _this.spacing,
      _this.actionsSpacing,
    );
  }
}
