// Widgetbook is still built on Flutter's own Material library.
// ignore: migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// The theme for Widgetbook's own UI, restated in Flutter's own Material
/// library.
///
/// Starts from the theme [MaterialUiCompatibilityBridge] provides, which
/// carries the colour scheme, text theme, platform and visual density, and
/// adds what Widgetbook's panels read from the gallery theme: its surface
/// colours, inputs, menus, tooltips, dividers, scrollbars and icons.
///
/// Each sub-theme copies exactly the fields `ThemeConfiguration` sets on it;
/// set a new field there, and copy it here too.
///
/// TODO(material-ui): drop once widgetbook supports material_ui.
/// https://linear.app/stream/issue/flu-703
legacy.ThemeData widgetbookThemeOf(BuildContext context) {
  final theme = Theme.of(context);
  final input = theme.inputDecorationTheme;
  final popupMenu = theme.popupMenuTheme;
  final menuStyle = theme.dropdownMenuTheme.menuStyle;
  final scrollbar = theme.scrollbarTheme;

  return legacy.Theme.of(context).copyWith(
    primaryColor: theme.primaryColor,
    scaffoldBackgroundColor: theme.scaffoldBackgroundColor,
    cardColor: theme.cardColor,
    dividerColor: theme.dividerColor,
    disabledColor: theme.disabledColor,
    hintColor: theme.hintColor,
    iconTheme: theme.iconTheme,
    inputDecorationTheme: legacy.InputDecorationThemeData(
      fillColor: input.fillColor,
      filled: input.filled,
      hintStyle: input.hintStyle,
      labelStyle: input.labelStyle,
      border: _legacyBorder(input.border),
      enabledBorder: _legacyBorder(input.enabledBorder),
      focusedBorder: _legacyBorder(input.focusedBorder),
      errorBorder: _legacyBorder(input.errorBorder),
    ),
    dropdownMenuTheme: legacy.DropdownMenuThemeData(
      menuStyle: legacy.MenuStyle(
        backgroundColor: menuStyle?.backgroundColor,
        surfaceTintColor: menuStyle?.surfaceTintColor,
        shape: menuStyle?.shape,
      ),
    ),
    popupMenuTheme: legacy.PopupMenuThemeData(
      color: popupMenu.color,
      surfaceTintColor: popupMenu.surfaceTintColor,
      shape: popupMenu.shape,
      textStyle: popupMenu.textStyle,
    ),
    tooltipTheme: legacy.TooltipThemeData(
      decoration: theme.tooltipTheme.decoration,
      textStyle: theme.tooltipTheme.textStyle,
    ),
    dividerTheme: legacy.DividerThemeData(
      color: theme.dividerTheme.color,
      thickness: theme.dividerTheme.thickness,
    ),
    scrollbarTheme: legacy.ScrollbarThemeData(
      thumbColor: scrollbar.thumbColor,
      trackColor: scrollbar.trackColor,
      radius: scrollbar.radius,
      thickness: scrollbar.thickness,
    ),
  );
}

legacy.InputBorder? _legacyBorder(InputBorder? border) {
  return switch (border) {
    OutlineInputBorder() => legacy.OutlineInputBorder(
      borderSide: border.borderSide,
      borderRadius: border.borderRadius,
      gapPadding: border.gapPadding,
    ),
    UnderlineInputBorder() => legacy.UnderlineInputBorder(
      borderSide: border.borderSide,
      borderRadius: border.borderRadius,
    ),
    _ => null,
  };
}
