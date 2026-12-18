import 'package:flutter/widgets.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_list_section_header_theme.dart';
import '../../theme/primitives/stream_spacing.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/semantics/stream_text_theme.dart';
import '../../theme/stream_theme_extensions.dart';

/// A header that separates the groups of a list.
///
/// Shows a title across the width of the list and an optional action at the end, such as a [StreamInlineLink] to
/// see all of a shortened group. Screen readers announce the title as a heading.
///
/// {@tool snippet}
///
/// A header over a group of channels:
///
/// ```dart
/// StreamListSectionHeader(title: const Text('Channels'))
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// A header over the first few results, with a link to all of them:
///
/// ```dart
/// StreamListSectionHeader(
///   title: const Text('People'),
///   action: StreamInlineLink(
///     label: const Text('See all'),
///     onPressed: showAllPeople,
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamListSectionHeaderTheme], for customizing the appearance.
///  * [StreamInlineLink], the usual action.
class StreamListSectionHeader extends StatelessWidget {
  /// Creates a list section header.
  StreamListSectionHeader({
    super.key,
    required Widget title,
    Widget? action,
  }) : props = .new(title: title, action: action);

  /// The properties that configure this list section header.
  final StreamListSectionHeaderProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).listSectionHeader;
    if (builder != null) return builder(context, props);
    return DefaultStreamListSectionHeader(props: props);
  }
}

/// Properties for configuring a [StreamListSectionHeader].
///
/// This class holds all the configuration options for a list section header,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamListSectionHeader], which uses these properties.
///  * [DefaultStreamListSectionHeader], the default implementation.
@immutable
final class StreamListSectionHeaderProps {
  /// Creates properties for a list section header.
  const StreamListSectionHeaderProps({
    required this.title,
    this.action,
  });

  /// The name of the group below the header.
  ///
  /// Typically a [Text]; the header provides its text style and marks it as a
  /// heading for screen readers.
  final Widget title;

  /// A control at the end of the header, such as a [StreamInlineLink].
  ///
  /// When null, the title takes the full width.
  final Widget? action;
}

/// The default implementation of [StreamListSectionHeader].
///
/// See also:
///
///  * [StreamListSectionHeader], the public API widget.
///  * [StreamListSectionHeaderProps], which configures this widget.
class DefaultStreamListSectionHeader extends StatelessWidget {
  /// Creates a default list section header with the given [props].
  const DefaultStreamListSectionHeader({super.key, required this.props});

  /// The properties that configure this list section header.
  final StreamListSectionHeaderProps props;

  @override
  Widget build(BuildContext context) {
    final theme = context.streamListSectionHeaderTheme;
    final defaults = _StreamListSectionHeaderThemeDefaults(context);

    final effectiveBackgroundColor = theme.backgroundColor ?? defaults.backgroundColor;
    final effectiveTitleTextStyle = defaults.titleTextStyle.merge(theme.titleTextStyle);
    final effectivePadding = theme.padding ?? defaults.padding;
    final effectiveActionSpacing = theme.actionSpacing ?? defaults.actionSpacing;

    return ColoredBox(
      color: effectiveBackgroundColor,
      child: Padding(
        padding: effectivePadding,
        child: Row(
          spacing: effectiveActionSpacing,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: effectiveTitleTextStyle,
                  child: props.title,
                ),
              ),
            ),
            ?props.action,
          ],
        ),
      ),
    );
  }
}

// Default theme values for [StreamListSectionHeader].
class _StreamListSectionHeaderThemeDefaults extends StreamListSectionHeaderThemeData {
  _StreamListSectionHeaderThemeDefaults(this._context);

  final BuildContext _context;

  late final StreamColorScheme _colorScheme = _context.streamColorScheme;
  late final StreamTextTheme _textTheme = _context.streamTextTheme;
  late final StreamSpacing _spacing = _context.streamSpacing;

  @override
  Color get backgroundColor => _colorScheme.backgroundSurfaceSubtle;

  @override
  TextStyle get titleTextStyle => _textTheme.captionEmphasis.copyWith(color: _colorScheme.textSecondary);

  @override
  EdgeInsetsGeometry get padding => EdgeInsets.symmetric(horizontal: _spacing.md, vertical: _spacing.xs);

  @override
  double get actionSpacing => _spacing.xs;
}
