import 'package:device_frame_plus/device_frame_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:stream_core_flutter/core.dart';
import 'package:widgetbook/widgetbook.dart';

import '../config/preview_configuration.dart';
import '../widgets/scoped_semantics_debugger.dart';

/// Wrapper widget that applies device frame and text scale to the preview.
///
/// Uses a nested [Navigator] so that dialogs and bottom sheets open within
/// the preview container rather than covering the entire gallery app.
///
/// The declarative [Navigator.pages] API is used instead of [onGenerateRoute]
/// so that theme changes propagate into the route content without recreating
/// the navigator (which would reset use-case state).
///
/// A [GlobalObjectKey] is used on the [Navigator] so that toggling the device
/// frame on/off reparents the navigator without losing state.
///
/// In Widgetbook's preview mode (`&preview`, used for embedding) the device
/// frame and the surrounding sheet are skipped so only the use case renders.
class PreviewWrapper extends StatelessWidget {
  const PreviewWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final previewConfig = context.watch<PreviewConfiguration>();

    final colorScheme = context.streamColorScheme;
    final boxShadow = context.streamBoxShadow;
    final radius = context.streamRadius;
    final spacing = context.streamSpacing;

    // Widgetbook's MaterialApp is built on Flutter's own Material library, so
    // its Localizations scope lacks material_ui's MaterialLocalizations.
    //
    // TODO(material-ui): drop once widgetbook supports material_ui.
    // https://linear.app/stream/issue/flu-703
    Widget content = Builder(
      builder: (context) => Localizations.override(
        context: context,
        delegates: GlobalMaterialLocalizations.delegates,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: .linear(previewConfig.textScale),
          ),
          child: Directionality(
            textDirection: previewConfig.textDirection,
            child: Navigator(
              key: const GlobalObjectKey('preview-navigator'),
              pages: [
                MaterialPage(
                  child: ScaffoldMessenger(
                    child: Scaffold(body: child),
                  ),
                ),
              ],
              // no-op as the preview page should never be popped
              onDidRemovePage: (_) {},
            ),
          ),
        ),
      ),
    );

    // Apply platform override to both Material theme and Stream theme so
    // that platform-aware primitives (e.g. StreamTypography)
    // resolve correctly for the selected platform.
    if (previewConfig.targetPlatform case final targetPlatform?) {
      content = _PlatformOverride(platform: targetPlatform, child: content);
    }

    content = ScopedSemanticsDebugger(
      enabled: previewConfig.showSemanticsDebugger,
      child: content,
    );

    if (WidgetbookState.of(context).previewMode) return content;

    if (previewConfig.showDeviceFrame) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.xl),
          child: DeviceFrame(
            device: previewConfig.selectedDevice,
            screen: content,
          ),
        ),
      );
    }

    // A use case can opt out of the bordered box with a GalleryPreview. It then
    // fills the preview area, so that, say, its scrollbar sits at the edge.
    if (!previewConfig.withContainerFor(WidgetbookState.of(context).path)) {
      return SizedBox.expand(child: content);
    }

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 900),
        margin: EdgeInsets.all(spacing.lg),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(radius.xl),
          boxShadow: boxShadow.elevation3,
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.all(radius.xl),
          border: Border.all(color: colorScheme.borderDefault),
        ),
        child: content,
      ),
    );
  }
}

/// Overrides the target platform for both Material and Stream themes.
///
/// Uses [StreamTheme.applyPlatform] to recompute platform-dependent
/// primitives while preserving all other theme customizations.
class _PlatformOverride extends StatelessWidget {
  const _PlatformOverride({
    required this.platform,
    required this.child,
  });

  final TargetPlatform platform;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final streamTheme = context.streamTheme;

    return Theme(
      data: theme.copyWith(
        platform: platform,
        extensions: {
          ...theme.extensions.values,
          streamTheme.applyPlatform(platform),
        },
      ),
      child: child,
    );
  }
}
