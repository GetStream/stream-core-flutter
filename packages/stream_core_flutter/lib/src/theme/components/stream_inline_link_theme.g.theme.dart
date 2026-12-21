// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'stream_inline_link_theme.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$StreamInlineLinkThemeData {
  bool get canMerge => true;

  static StreamInlineLinkThemeData? lerp(
    StreamInlineLinkThemeData? a,
    StreamInlineLinkThemeData? b,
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

    return StreamInlineLinkThemeData(
      style: StreamInlineLinkStyle.lerp(a.style, b.style, t),
    );
  }

  StreamInlineLinkThemeData copyWith({StreamInlineLinkStyle? style}) {
    final _this = (this as StreamInlineLinkThemeData);

    return StreamInlineLinkThemeData(style: style ?? _this.style);
  }

  StreamInlineLinkThemeData merge(StreamInlineLinkThemeData? other) {
    final _this = (this as StreamInlineLinkThemeData);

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

    final _this = (this as StreamInlineLinkThemeData);
    final _other = (other as StreamInlineLinkThemeData);

    return _other.style == _this.style;
  }

  @override
  int get hashCode {
    final _this = (this as StreamInlineLinkThemeData);

    return Object.hash(runtimeType, _this.style);
  }
}

mixin _$StreamInlineLinkStyle {
  bool get canMerge => true;

  static StreamInlineLinkStyle? lerp(
    StreamInlineLinkStyle? a,
    StreamInlineLinkStyle? b,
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

    return StreamInlineLinkStyle(
      foregroundColor: WidgetStateProperty.lerp<Color?>(
        a.foregroundColor,
        b.foregroundColor,
        t,
        Color.lerp,
      ),
      textStyle: WidgetStateProperty.lerp<TextStyle?>(
        a.textStyle,
        b.textStyle,
        t,
        TextStyle.lerp,
      ),
    );
  }

  StreamInlineLinkStyle copyWith({
    WidgetStateProperty<Color?>? foregroundColor,
    WidgetStateProperty<TextStyle?>? textStyle,
  }) {
    final _this = (this as StreamInlineLinkStyle);

    return StreamInlineLinkStyle(
      foregroundColor: foregroundColor ?? _this.foregroundColor,
      textStyle: textStyle ?? _this.textStyle,
    );
  }

  StreamInlineLinkStyle merge(StreamInlineLinkStyle? other) {
    final _this = (this as StreamInlineLinkStyle);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      foregroundColor: other.foregroundColor,
      textStyle: other.textStyle,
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

    final _this = (this as StreamInlineLinkStyle);
    final _other = (other as StreamInlineLinkStyle);

    return _other.foregroundColor == _this.foregroundColor &&
        _other.textStyle == _this.textStyle;
  }

  @override
  int get hashCode {
    final _this = (this as StreamInlineLinkStyle);

    return Object.hash(runtimeType, _this.foregroundColor, _this.textStyle);
  }
}
