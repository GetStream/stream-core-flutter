import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_modal_header_theme.dart';
import '../../theme/primitives/stream_spacing.dart';
import '../../theme/semantics/stream_text_theme.dart';
import '../../theme/stream_theme_extensions.dart';
import '../../utils/device_segmentation.dart';
import 'internal/stream_modal_parts.dart';

// The height of a header button, which the title row keeps even without one.
const _kHeaderTitleMinHeight = 40.0;

/// The header of a modal, such as a [StreamModalDialog]: a start-aligned
/// [title] and [subtitle] between an optional [leading] widget and the
/// [trailing] widget and close button.
///
/// Pass it as [StreamModalDialog.header]. The dialog keeps the header pinned
/// above its body while the body scrolls.
///
/// Unlike [StreamSheetHeader], nothing is implied as [leading]: pass a back
/// button there when the modal has one. The close button sits at the trailing
/// edge, after [trailing], and pops the modal unless [onClose] says
/// otherwise.
///
/// The header is styled by [StreamModalHeaderTheme], which every modal that
/// draws one shares.
///
/// {@tool snippet}
///
/// A header with a back button and an extra action before the close button:
///
/// ```dart
/// StreamModalHeader(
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
///  * [StreamModalHeaderStyle], for customizing its appearance.
///  * [DefaultStreamModalHeader], the default implementation.
@experimental
class StreamModalHeader extends StatelessWidget {
  /// Creates a modal header.
  StreamModalHeader({
    super.key,
    Widget? leading,
    Widget? title,
    Widget? subtitle,
    Widget? trailing,
    bool showCloseButton = true,
    VoidCallback? onClose,
    bool excludeHeaderSemantics = false,
    StreamModalHeaderStyle? style,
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
  final StreamModalHeaderProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).modalHeader;
    if (builder != null) return builder(context, props);
    return DefaultStreamModalHeader(props: props);
  }
}

/// Properties for configuring a [StreamModalHeader].
///
/// This class holds all the configuration options for a modal header,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamModalHeader], which uses these properties.
///  * [DefaultStreamModalHeader], the default implementation.
@experimental
class StreamModalHeaderProps {
  /// Creates properties for a modal header.
  const StreamModalHeaderProps({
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
  /// [StreamModalHeaderStyle.titleTextStyle] and keeps it to one line.
  /// Unless [excludeHeaderSemantics] is true, it is read out as a heading and
  /// names the modal.
  final Widget? title;

  /// A line below the [title].
  ///
  /// Typically a [Text]; the header gives it
  /// [StreamModalHeaderStyle.subtitleTextStyle] and keeps it to one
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
  /// Defaults to [Navigator.maybePop], so a [PopScope] around the modal can
  /// keep it open.
  final VoidCallback? onClose;

  /// Whether to leave the heading role off the [title].
  ///
  /// When true, the title is neither read out as a heading nor names the
  /// modal. Use it when the title widget carries its own semantics.
  final bool excludeHeaderSemantics;

  /// The style of this header.
  ///
  /// Each field falls back to [StreamModalHeaderThemeData.style], and then to
  /// the design system default.
  final StreamModalHeaderStyle? style;
}

/// The default implementation of [StreamModalHeader].
///
/// See also:
///
///  * [StreamModalHeader], the public API widget.
///  * [StreamModalHeaderProps], which configures this widget.
@experimental
class DefaultStreamModalHeader extends StatelessWidget {
  /// Creates a default modal header with the given [props].
  const DefaultStreamModalHeader({super.key, required this.props});

  /// The properties that configure this header.
  final StreamModalHeaderProps props;

  @override
  Widget build(BuildContext context) {
    final style = _StreamModalHeaderStyleDefaults(
      context,
    ).merge(context.streamModalHeaderTheme.style).merge(props.style);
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

// Default style values for [StreamModalHeader].
class _StreamModalHeaderStyleDefaults extends StreamModalHeaderStyle {
  _StreamModalHeaderStyleDefaults(this._context);

  final BuildContext _context;

  late final StreamSpacing _spacing = _context.streamSpacing;
  late final StreamTextTheme _textTheme = _context.streamTextTheme;
  late final bool _isDesktopOrWeb = isDesktopOrWeb(_context);

  @override
  EdgeInsetsGeometry get padding {
    final padding = _isDesktopOrWeb ? _spacing.xl : _spacing.md;
    return EdgeInsets.fromLTRB(padding, padding, padding, 0);
  }

  @override
  TextStyle get titleTextStyle => _textTheme.headingSm.copyWith(color: _context.streamColorScheme.textPrimary);

  @override
  TextStyle get subtitleTextStyle =>
      _textTheme.captionDefault.copyWith(color: _context.streamColorScheme.textSecondary);

  @override
  double get spacing => _isDesktopOrWeb ? _spacing.md : _spacing.sm;

  @override
  double get actionsSpacing => _spacing.xs;
}
