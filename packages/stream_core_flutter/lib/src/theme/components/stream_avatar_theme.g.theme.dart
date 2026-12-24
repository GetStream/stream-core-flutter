// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'stream_avatar_theme.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$StreamAvatarThemeData {
  bool get canMerge => true;

  static StreamAvatarThemeData? lerp(
    StreamAvatarThemeData? a,
    StreamAvatarThemeData? b,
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

    return StreamAvatarThemeData(
      size: t < 0.5 ? a.size : b.size,
      backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
      foregroundColor: Color.lerp(a.foregroundColor, b.foregroundColor, t),
      border: BoxBorder.lerp(a.border, b.border, t),
      isFloating: t < 0.5 ? a.isFloating : b.isFloating,
      floatingElevation: lerpDouble$(
        a.floatingElevation,
        b.floatingElevation,
        t,
      ),
      shadowColor: Color.lerp(a.shadowColor, b.shadowColor, t),
    );
  }

  StreamAvatarThemeData copyWith({
    StreamAvatarSize? size,
    Color? backgroundColor,
    Color? foregroundColor,
    BoxBorder? border,
    bool? isFloating,
    double? floatingElevation,
    Color? shadowColor,
  }) {
    final _this = (this as StreamAvatarThemeData);

    return StreamAvatarThemeData(
      size: size ?? _this.size,
      backgroundColor: backgroundColor ?? _this.backgroundColor,
      foregroundColor: foregroundColor ?? _this.foregroundColor,
      border: border ?? _this.border,
      isFloating: isFloating ?? _this.isFloating,
      floatingElevation: floatingElevation ?? _this.floatingElevation,
      shadowColor: shadowColor ?? _this.shadowColor,
    );
  }

  StreamAvatarThemeData merge(StreamAvatarThemeData? other) {
    final _this = (this as StreamAvatarThemeData);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      size: other.size,
      backgroundColor: other.backgroundColor,
      foregroundColor: other.foregroundColor,
      border: other.border,
      isFloating: other.isFloating,
      floatingElevation: other.floatingElevation,
      shadowColor: other.shadowColor,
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

    final _this = (this as StreamAvatarThemeData);
    final _other = (other as StreamAvatarThemeData);

    return _other.size == _this.size &&
        _other.backgroundColor == _this.backgroundColor &&
        _other.foregroundColor == _this.foregroundColor &&
        _other.border == _this.border &&
        _other.isFloating == _this.isFloating &&
        _other.floatingElevation == _this.floatingElevation &&
        _other.shadowColor == _this.shadowColor;
  }

  @override
  int get hashCode {
    final _this = (this as StreamAvatarThemeData);

    return Object.hash(
      runtimeType,
      _this.size,
      _this.backgroundColor,
      _this.foregroundColor,
      _this.border,
      _this.isFloating,
      _this.floatingElevation,
      _this.shadowColor,
    );
  }
}
