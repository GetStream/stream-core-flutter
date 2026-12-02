import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:widgetbook/widgetbook.dart';

import '../config/preview_configuration.dart';

/// Sets how the gallery previews the use case that builds it.
///
/// The gallery draws each use case in a bordered box at most 540 wide. Wrap a
/// use case whose layout depends on the width, such as one that collapses
/// below a breakpoint, in a [GalleryPreview] with [withContainer] set to false
/// to draw it straight on the preview area instead.
///
/// The setting holds only while the use case that set it is shown.
class GalleryPreview extends StatefulWidget {
  const GalleryPreview({super.key, this.withContainer = true, required this.child});

  /// Whether the use case is drawn in the gallery's bordered preview box.
  final bool withContainer;

  /// The use case.
  final Widget child;

  @override
  State<GalleryPreview> createState() => _GalleryPreviewState();
}

class _GalleryPreviewState extends State<GalleryPreview> {
  String? _path;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _path = WidgetbookState.of(context).path;
    _report();
  }

  @override
  void didUpdateWidget(GalleryPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.withContainer != widget.withContainer) _report();
  }

  void _report() {
    final path = _path;
    if (path == null) return;

    final config = context.read<PreviewConfiguration>();
    final withContainer = widget.withContainer;
    // The preview box is drawn above this widget, which is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => config.setWithContainer(path, withContainer: withContainer));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
