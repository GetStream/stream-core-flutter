import 'package:flutter/material.dart';
import 'package:meta/meta.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_modal_dialog_theme.dart';
import '../../theme/stream_theme_extensions.dart';
import 'internal/stream_modal_parts.dart';

// The height of a header button, which the title row keeps even without one.
const _kHeaderTitleMinHeight = 40.0;

/// The header of a [StreamModalDialog]: a start-aligned [title] and
/// [subtitle] between an optional [leading] widget and the [trailing] widget
/// and close button.
///
/// Pass it as [StreamModalDialog.header]. The dialog keeps the header pinned
/// above its body while the body scrolls.
///
/// Unlike [StreamSheetHeader], nothing is implied as [leading]: pass a back
/// button there when the dialog has one. The close button sits at the trailing
/// edge, after [trailing], and pops the dialog unless [onClose] says
/// otherwise.
///
/// {@tool snippet}
///
/// A header with a back button and an extra action before the close button:
///
/// ```dart
/// StreamModalDialogHeader(
///   leading: StreamButton.icon(
///     icon: Icon(context.streamIcons.arrowLeft),
///     style: StreamButtonStyle.secondary,
///     type: StreamButtonType.ghost,
///     onPressed: goBack,
///   ),
///   title: const Text('Settings'),
///   subtitle: const Text('Audio and video'),
///   trailing: StreamButton.icon(
///     icon: Icon(context.streamIcons.more),
///     style: StreamButtonStyle.secondary,
///     type: StreamButtonType.ghost,
///     onPressed: openMenu,
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamModalDialog], which shows this header above its body.
///  * [StreamModalDialogHeaderStyle], for customizing its appearance.
///  * [DefaultStreamModalDialogHeader], the default implementation.
@experimental
class StreamModalDialogHeader extends StatelessWidget {
  /// Creates a modal dialog header.
  StreamModalDialogHeader({
    super.key,
    Widget? leading,
    Widget? title,
    Widget? subtitle,
    Widget? trailing,
    bool showCloseButton = true,
    VoidCallback? onClose,
    bool excludeHeaderSemantics = false,
    StreamModalDialogHeaderStyle? style,
  }) : props = .new(
         leading: leading,
         title: title,
         subtitle: subtitle,
         trailing: trailing,
         showCloseButton: showCloseButton,
         onClose: onClose,
         excludeHeaderSemantics: excludeHeaderSemantics,
         style: style,
       );

  /// The properties that configure this header.
  final StreamModalDialogHeaderProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).modalDialogHeader;
    if (builder != null) return builder(context, props);
    return DefaultStreamModalDialogHeader(props: props);
  }
}

/// Properties for configuring a [StreamModalDialogHeader].
///
/// This class holds all the configuration options for a modal dialog header,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamModalDialogHeader], which uses these properties.
///  * [DefaultStreamModalDialogHeader], the default implementation.
@experimental
class StreamModalDialogHeaderProps {
  /// Creates properties for a modal dialog header.
  const StreamModalDialogHeaderProps({
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.showCloseButton = true,
    this.onClose,
    this.excludeHeaderSemantics = false,
    this.style,
  });

  /// A widget drawn before the [title], such as a back button.
  ///
  /// Nothing is drawn there when null.
  final Widget? leading;

  /// The title, at the start of the header.
  ///
  /// Typically a [Text]; the header gives it
  /// [StreamModalDialogHeaderStyle.titleTextStyle] and keeps it to one line.
  /// Unless [excludeHeaderSemantics] is true, it is read out as a heading and
  /// names the dialog.
  final Widget? title;

  /// A line below the [title].
  ///
  /// Typically a [Text]; the header gives it
  /// [StreamModalDialogHeaderStyle.subtitleTextStyle] and keeps it to one
  /// line.
  final Widget? subtitle;

  /// A widget drawn after the [title], before the close button.
  ///
  /// Typically a [StreamButton.icon]. Pass a [Row] for several.
  final Widget? trailing;

  /// Whether the header draws a close button at its trailing edge.
  final bool showCloseButton;

  /// Called when the close button is pressed.
  ///
  /// Defaults to [Navigator.maybePop], so a [PopScope] around the dialog can
  /// keep it open.
  final VoidCallback? onClose;

  /// Whether to leave the heading role off the [title].
  ///
  /// When true, the title is neither read out as a heading nor names the
  /// dialog. Use it when the title widget carries its own semantics.
  final bool excludeHeaderSemantics;

  /// The style of this header.
  ///
  /// Each field falls back to [StreamModalDialogThemeData.headerStyle], and
  /// then to the design system default.
  final StreamModalDialogHeaderStyle? style;
}

/// The default implementation of [StreamModalDialogHeader].
///
/// See also:
///
///  * [StreamModalDialogHeader], the public API widget.
///  * [StreamModalDialogHeaderProps], which configures this widget.
@experimental
class DefaultStreamModalDialogHeader extends StatelessWidget {
  /// Creates a default modal dialog header with the given [props].
  const DefaultStreamModalDialogHeader({super.key, required this.props});

  /// The properties that configure this header.
  final StreamModalDialogHeaderProps props;

  @override
  Widget build(BuildContext context) {
    final style = resolveStreamModalDialogTheme(context).headerStyle!.merge(props.style);
    final effectivePadding = style.padding!;
    final effectiveSpacing = style.spacing!;
    final effectiveActionsSpacing = style.actionsSpacing!;
    final effectiveTitleTextStyle = style.titleTextStyle!;
    final effectiveSubtitleTextStyle = style.subtitleTextStyle!;

    Widget? heading;
    if (props.title != null || props.subtitle != null) {
      heading = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: context.streamSpacing.xxs,
        children: [
          if (props.title case final title?)
            DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: effectiveTitleTextStyle,
              child: title,
            ),
          if (props.subtitle case final subtitle?)
            DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: effectiveSubtitleTextStyle,
              child: subtitle,
            ),
        ],
      );

      if (!props.excludeHeaderSemantics) {
        heading = Semantics(
          header: true,
          namesRoute: StreamModalHeaderScope.titleNamesRouteOf(context),
          child: heading,
        );
      }

      heading = MergeSemantics(child: heading);
    }

    final trailing = [
      ?props.trailing,
      if (props.showCloseButton) StreamModalCloseButton(onPressed: props.onClose),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Padding(
        padding: effectivePadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: effectiveSpacing,
          children: [
            ?props.leading,
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: _kHeaderTitleMinHeight),
                alignment: AlignmentDirectional.centerStart,
                child: heading,
              ),
            ),
            if (trailing.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: effectiveActionsSpacing,
                children: trailing,
              ),
          ],
        ),
      ),
    );
  }
}
