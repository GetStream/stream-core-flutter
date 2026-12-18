// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'stream_search_input_theme.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$StreamSearchInputThemeData {
  bool get canMerge => true;

  static StreamSearchInputThemeData? lerp(
    StreamSearchInputThemeData? a,
    StreamSearchInputThemeData? b,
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

    return StreamSearchInputThemeData(
      style: StreamTextInputStyle.lerp(a.style, b.style, t),
    );
  }

  StreamSearchInputThemeData copyWith({StreamTextInputStyle? style}) {
    final _this = (this as StreamSearchInputThemeData);

    return StreamSearchInputThemeData(style: style ?? _this.style);
  }

  StreamSearchInputThemeData merge(StreamSearchInputThemeData? other) {
    final _this = (this as StreamSearchInputThemeData);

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

    final _this = (this as StreamSearchInputThemeData);
    final _other = (other as StreamSearchInputThemeData);

    return _other.style == _this.style;
  }

  @override
  int get hashCode {
    final _this = (this as StreamSearchInputThemeData);

    return Object.hash(runtimeType, _this.style);
  }
}
