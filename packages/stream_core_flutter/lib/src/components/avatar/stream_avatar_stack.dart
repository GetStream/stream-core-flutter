import 'package:flutter/material.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_avatar_theme.dart';
import '../../theme/components/stream_badge_count_theme.dart';
import '../../theme/stream_theme_extensions.dart';
import '../badge/stream_badge_count.dart';
import '../common/stream_flex.dart';

/// Predefined avatar stack sizes.
///
/// Each size corresponds to a specific diameter in logical pixels.
///
/// See also:
///
///  * [StreamAvatarStack], which uses these size variants.
enum StreamAvatarStackSize {
  /// Extra small avatar stack (20px diameter).
  xs(20),

  /// Small avatar stack (24px diameter).
  sm(24),

  /// Medium avatar stack (32px diameter).
  md(32);

  /// Constructs a [StreamAvatarStackSize] with the given diameter.
  const StreamAvatarStackSize(this.value);

  /// The diameter of the avatar stack in logical pixels.
  final double value;
}

/// A widget that displays a stack of [StreamAvatar] widgets with overlap.
///
/// This is useful for showing multiple participants in a chat, group, or team.
/// The [size], [overlap], and [max] can be customized.
///
/// {@tool snippet}
///
/// Basic usage with default size and overlap:
///
/// ```dart
/// StreamAvatarStack(
///   children: [
///     StreamAvatar(placeholder: (context) => Text('A')),
///     StreamAvatar(placeholder: (context) => Text('B')),
///     StreamAvatar(placeholder: (context) => Text('C')),
///   ],
/// )
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// With max limit showing overflow badge:
///
/// ```dart
/// StreamAvatarStack(
///   max: 3,
///   children: [
///     StreamAvatar(placeholder: (context) => Text('A')),
///     StreamAvatar(placeholder: (context) => Text('B')),
///     StreamAvatar(placeholder: (context) => Text('C')),
///     StreamAvatar(placeholder: (context) => Text('D')),
///     StreamAvatar(placeholder: (context) => Text('E')),
///   ],
/// )
/// // Shows: [A] [B] [C] [StreamBadgeCount with +2]
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// Custom size and overlap:
///
/// ```dart
/// StreamAvatarStack(
///   size: StreamAvatarStackSize.sm,
///   overlap: 0.5, // 50% overlap
///   children: [
///     StreamAvatar(placeholder: (context) => Text('A')),
///     StreamAvatar(placeholder: (context) => Text('B')),
///     StreamAvatar(placeholder: (context) => Text('C')),
///   ],
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamAvatarStackSize], which defines the available size variants.
///  * [StreamAvatar], the individual avatar widget.
///  * [StreamBadgeCount], used for the overflow indicator.
///  * [StreamAvatarThemeData], for customizing avatar theme properties.
class StreamAvatarStack extends StatelessWidget {
  /// Creates a [StreamAvatarStack] with the given children.
  ///
  /// The [children] are typically [StreamAvatar] widgets.
  /// The [overlap] controls how much each avatar overlaps the previous one,
  /// ranging from 0.0 (no overlap) to 1.0 (fully stacked).
  StreamAvatarStack({
    super.key,
    StreamAvatarStackSize? size,
    required Iterable<Widget> children,
    double overlap = 0.33,
    int max = 5,
    bool isFloating = false,
    String? semanticsLabel,
  }) : assert(max >= 2, 'max must be at least 2'),
       props = .new(
         size: size,
         children: children,
         overlap: overlap,
         max: max,
         isFloating: isFloating,
         semanticsLabel: semanticsLabel,
       );

  /// The properties that configure this avatar stack.
  final StreamAvatarStackProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).avatarStack;
    if (builder != null) return builder(context, props);
    return DefaultStreamAvatarStack(props: props);
  }
}

/// Properties for configuring a [StreamAvatarStack].
///
/// This class holds all the configuration options for an avatar stack,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamAvatarStack], which uses these properties.
///  * [DefaultStreamAvatarStack], the default implementation.
class StreamAvatarStackProps {
  /// Creates properties for an avatar stack.
  const StreamAvatarStackProps({
    this.size,
    required this.children,
    this.overlap = 0.33,
    this.max = 5,
    this.isFloating = false,
    this.semanticsLabel,
  });

  /// The list of widgets to display in the stack.
  ///
  /// Typically a list of [StreamAvatar] widgets.
  final Iterable<Widget> children;

  /// The size of the avatar stack.
  ///
  /// If null, defaults to [StreamAvatarStackSize.sm].
  final StreamAvatarStackSize? size;

  /// How much each avatar overlaps the previous one, as a fraction of size.
  ///
  /// - `0.0`: No overlap (side by side)
  /// - `0.33`: 33% overlap (default)
  /// - `1.0`: Fully stacked
  final double overlap;

  /// Maximum number of avatars to display before showing overflow badge.
  ///
  /// When [children] exceeds this value, displays [max] avatars followed
  /// by a [StreamBadgeCount] showing the overflow count.
  ///
  /// Must be at least 2. Defaults to 5.
  final int max;

  /// Whether each individual avatar is in a floating state, rendering with a drop shadow.
  ///
  /// Defaults to false. The elevation used is [StreamAvatarThemeData.floatingElevation],
  /// falling back to `3`.
  final bool isFloating;

  /// Screen-reader label for the avatar stack.
  ///
  /// When null (the default), the stack composes through — each child's own
  /// [StreamAvatar.semanticsLabel] applies. When non-null, the stack is
  /// exposed as a single labeled image node and its children (including the
  /// "+N" overflow badge) are dropped from the semantics tree.
  final String? semanticsLabel;
}

/// The default implementation of [StreamAvatarStack].
///
/// This widget renders the avatar stack with theming support.
/// It's used as the default factory implementation in [StreamComponentFactory].
///
/// See also:
///
///  * [StreamAvatarStack], the public API widget.
///  * [StreamAvatarStackProps], which configures this widget.
class DefaultStreamAvatarStack extends StatelessWidget {
  /// Creates a default avatar stack with the given [props].
  const DefaultStreamAvatarStack({super.key, required this.props});

  /// The properties that configure this avatar stack.
  final StreamAvatarStackProps props;

  @override
  Widget build(BuildContext context) {
    if (props.children.isEmpty) return const SizedBox.shrink();

    final avatarTheme = context.streamAvatarTheme;
    final colorScheme = context.streamColorScheme;

    final effectiveSize = props.size ?? StreamAvatarStackSize.sm;
    final avatarSize = _avatarSizeForStackSize(effectiveSize);
    final extraBadgeSize = _badgeCountSizeForStackSize(effectiveSize);

    final diameter = avatarSize.value;

    final visible = props.children.take(props.max).toList();
    final extraCount = props.children.length - visible.length;

    const avatarBorderWidth = 2.0;

    var stack = MediaQuery.withNoTextScaling(
      child: StreamAvatarTheme(
        data: StreamAvatarThemeData(
          size: avatarSize,
          border: Border.all(
            width: avatarBorderWidth,
            color: colorScheme.borderOnInverse,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
          isFloating: props.isFloating,
          floatingElevation: avatarTheme.floatingElevation,
          shadowColor: avatarTheme.shadowColor,
        ),
        child: StreamRow(
          spacing: -diameter * props.overlap,
          children: [
            ...visible,
            if (extraCount > 0)
              StreamBadgeCount(
                label: '+$extraCount',
                size: extraBadgeSize,
              ),
          ],
        ),
      ),
    );

    if (props.semanticsLabel case final label?) {
      stack = Semantics(
        label: label,
        image: true,
        excludeSemantics: true,
        child: stack,
      );
    }

    return stack;
  }

  // Returns the appropriate avatar size for the given stack size.
  StreamAvatarSize _avatarSizeForStackSize(
    StreamAvatarStackSize size,
  ) => switch (size) {
    .xs => StreamAvatarSize.xs,
    .sm => StreamAvatarSize.sm,
    .md => StreamAvatarSize.md,
  };

  // Returns the appropriate badge count size for the given stack size.
  StreamBadgeCountSize _badgeCountSizeForStackSize(
    StreamAvatarStackSize size,
  ) => switch (size) {
    .xs => StreamBadgeCountSize.xs,
    .sm => StreamBadgeCountSize.sm,
    .md => StreamBadgeCountSize.md,
  };
}
