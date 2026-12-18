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
      textStyle: WidgetStateProperty.lerp<TextStyle?>(
        a.textStyle,
        b.textStyle,
        t,
        TextStyle.lerp,
      ),
    );
  }

  StreamInlineLinkThemeData copyWith({
    WidgetStateProperty<TextStyle?>? textStyle,
  }) {
    final _this = (this as StreamInlineLinkThemeData);

    return StreamInlineLinkThemeData(textStyle: textStyle ?? _this.textStyle);
  }

  StreamInlineLinkThemeData merge(StreamInlineLinkThemeData? other) {
    final _this = (this as StreamInlineLinkThemeData);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(textStyle: other.textStyle);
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

    return _other.textStyle == _this.textStyle;
  }

  @override
  int get hashCode {
    final _this = (this as StreamInlineLinkThemeData);

    return Object.hash(runtimeType, _this.textStyle);
  }
}
