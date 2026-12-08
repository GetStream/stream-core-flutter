// The one file in lib/ that imports Flutter's own Material library, for
// dependencies still built on it.
//
// TODO(material-ui): delete once flutter_markdown_plus supports material_ui.
// https://linear.app/stream/issue/flu-701
// https://github.com/foresightmobile/flutter_markdown_plus/issues/144
// ignore: migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

/// Restates [theme] as Flutter's own Material `ThemeData`, cached per
/// instance.
///
/// Maps what `MarkdownStyleSheet.fromTheme` reads, plus what Flutter's own
/// `SelectableText`, selection handles and `Scrollbar` read.
legacy.ThemeData legacyThemeOf(ThemeData theme) => _legacyThemes[theme] ??= _legacyThemeFrom(theme);

final _legacyThemes = Expando<legacy.ThemeData>('legacyThemeOf');

legacy.ThemeData _legacyThemeFrom(ThemeData theme) {
  final colorScheme = theme.colorScheme;
  final textTheme = theme.textTheme;
  final selection = theme.textSelectionTheme;
  final scrollbar = theme.scrollbarTheme;

  return legacy.ThemeData(
    useMaterial3: theme.useMaterial3,
    platform: theme.platform,
    visualDensity: legacy.VisualDensity(
      horizontal: theme.visualDensity.horizontal,
      vertical: theme.visualDensity.vertical,
    ),
    colorScheme: legacy.ColorScheme(
      brightness: colorScheme.brightness,
      primary: colorScheme.primary,
      onPrimary: colorScheme.onPrimary,
      secondary: colorScheme.secondary,
      onSecondary: colorScheme.onSecondary,
      error: colorScheme.error,
      onError: colorScheme.onError,
      surface: colorScheme.surface,
      onSurface: colorScheme.onSurface,
      surfaceContainerHighest: colorScheme.surfaceContainerHighest,
    ),
    primaryColor: theme.primaryColor,
    cardColor: theme.cardColor,
    dividerColor: theme.dividerColor,
    cardTheme: legacy.CardThemeData(color: theme.cardTheme.color),
    iconTheme: theme.iconTheme,
    textTheme: legacy.TextTheme(
      displayMedium: textTheme.displayMedium,
      displaySmall: textTheme.displaySmall,
      headlineMedium: textTheme.headlineMedium,
      headlineSmall: textTheme.headlineSmall,
      titleLarge: textTheme.titleLarge,
      titleMedium: textTheme.titleMedium,
      bodyLarge: textTheme.bodyLarge,
      bodyMedium: textTheme.bodyMedium,
    ),
    textSelectionTheme: legacy.TextSelectionThemeData(
      cursorColor: selection.cursorColor,
      selectionColor: selection.selectionColor,
      selectionHandleColor: selection.selectionHandleColor,
    ),
    scrollbarTheme: legacy.ScrollbarThemeData(
      thumbVisibility: scrollbar.thumbVisibility,
      thickness: scrollbar.thickness,
      trackVisibility: scrollbar.trackVisibility,
      interactive: scrollbar.interactive,
      radius: scrollbar.radius,
      thumbColor: scrollbar.thumbColor,
      trackColor: scrollbar.trackColor,
      trackBorderColor: scrollbar.trackBorderColor,
      crossAxisMargin: scrollbar.crossAxisMargin,
      mainAxisMargin: scrollbar.mainAxisMargin,
      minThumbLength: scrollbar.minThumbLength,
    ),
  );
}

/// Provides the ambient theme, restated by [legacyThemeOf], to [child], a
/// subtree built on Flutter's own Material library.
///
/// Flutter's own `Theme` installs its own `IconTheme`; the ambient one is
/// kept, so widgets inside [child] see the same icon theme as outside it.
class LegacyMaterialTheme extends StatelessWidget {
  /// Creates a [LegacyMaterialTheme] around [child].
  const LegacyMaterialTheme({super.key, required this.child});

  /// The subtree built on Flutter's own Material library.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return legacy.Theme(
      data: legacyThemeOf(Theme.of(context)),
      child: IconTheme(data: IconTheme.of(context), child: child),
    );
  }
}
