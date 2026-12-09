import 'package:flutter/material.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_badge_notification_theme.dart';
import '../../theme/primitives/stream_spacing.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/semantics/stream_text_theme.dart';
import '../../theme/stream_theme_extensions.dart';

/// A colored badge that flags a count or an unread state.
///
/// Shows a count such as "5" or "99+" in a bordered pill.
/// [StreamBadgeNotification.dot], or an empty label, shows a dot inside a
/// bordered circle of the same height instead, for example a 10px dot in the
/// 20px [StreamBadgeNotificationSize.sm] badge. Unlike [StreamBadgeCount], it
/// uses prominent colored backgrounds.
///
/// When given a child, the badge is drawn over the child's top-end corner.
///
/// The badge has three visual types controlled by
/// [StreamBadgeNotificationType]:
///
///  * [StreamBadgeNotificationType.primary] — Brand accent background.
///  * [StreamBadgeNotificationType.error] — Error/red background.
///  * [StreamBadgeNotificationType.neutral] — Muted gray background.
///
/// {@tool snippet}
///
/// Basic usage (standalone badge):
///
/// ```dart
/// StreamBadgeNotification(label: '3')
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// With a child widget (automatically positioned):
///
/// ```dart
/// StreamBadgeNotification(
///   label: '5',
///   child: Icon(Icons.chat_bubble_outline),
/// )
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// Custom positioning:
///
/// ```dart
/// StreamBadgeNotification(
///   label: '3',
///   alignment: Alignment.topRight,
///   offset: Offset(2, -2),
///   child: StreamAvatar(placeholder: (context) => Text('AB')),
/// )
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// Error variant:
///
/// ```dart
/// StreamBadgeNotification(
///   label: '!',
///   type: StreamBadgeNotificationType.error,
/// )
/// ```
/// {@end-tool}
///
/// ## Theming
///
/// [StreamBadgeNotification] uses [StreamBadgeNotificationThemeData] for
/// default styling. Colors are determined by the current [StreamColorScheme].
///
/// See also:
///
///  * [StreamBadgeNotificationSize], the available size variants.
///  * [StreamBadgeNotificationType], the available style variants.
///  * [StreamBadgeNotificationThemeData], for customizing appearance.
///  * [StreamBadgeNotificationTheme], for overriding theme in a subtree.
///  * [StreamBadgeCount], a neutral count badge without colored backgrounds.
class StreamBadgeNotification extends StatelessWidget {
  /// Creates a badge notification indicator.
  ///
  /// If [child] is provided, the badge is automatically positioned relative
  /// to the child using a [Stack], similar to Flutter's [Badge] widget.
  /// Use [alignment] and [offset] to fine-tune placement. The badge ignores
  /// pointer events, so it never blocks taps meant for [child].
  StreamBadgeNotification({
    super.key,
    StreamBadgeNotificationType? type,
    StreamBadgeNotificationSize? size,
    required String label,
    String? semanticLabel,
    Widget? child,
    AlignmentGeometry? alignment,
    Offset? offset,
  }) : props = .new(
         type: type,
         size: size,
         label: label,
         semanticLabel: semanticLabel,
         child: child,
         alignment: alignment,
         offset: offset,
       );

  /// Creates a badge that shows a dot instead of a count.
  ///
  /// Equivalent to [StreamBadgeNotification.new] with an empty `label`.
  /// Without a [semanticLabel], screen readers announce nothing for the dot.
  ///
  /// {@tool snippet}
  ///
  /// ```dart
  /// StreamBadgeNotification.dot(semanticLabel: 'Unread')
  /// ```
  /// {@end-tool}
  StreamBadgeNotification.dot({
    super.key,
    StreamBadgeNotificationType? type,
    StreamBadgeNotificationSize? size,
    String? semanticLabel,
    Widget? child,
    AlignmentGeometry? alignment,
    Offset? offset,
  }) : props = .new(
         type: type,
         size: size,
         label: '',
         semanticLabel: semanticLabel,
         child: child,
         alignment: alignment,
         offset: offset,
       );

  /// The properties that configure this badge notification.
  final StreamBadgeNotificationProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).badgeNotification;
    if (builder != null) return builder(context, props);
    return DefaultStreamBadgeNotification(props: props);
  }
}

/// Properties for configuring a [StreamBadgeNotification].
///
/// This class holds all the configuration options for a badge notification,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamBadgeNotification], which uses these properties.
///  * [DefaultStreamBadgeNotification], the default implementation.
class StreamBadgeNotificationProps {
  /// Creates properties for a badge notification.
  const StreamBadgeNotificationProps({
    this.type,
    this.size,
    required this.label,
    this.semanticLabel,
    this.child,
    this.alignment,
    this.offset,
  });

  /// The visual type determining the badge background color.
  ///
  /// If null, defaults to [StreamBadgeNotificationType.primary].
  final StreamBadgeNotificationType? type;

  /// The size of the badge.
  ///
  /// If null, uses [StreamBadgeNotificationThemeData.size], or falls back to
  /// [StreamBadgeNotificationSize.sm].
  final StreamBadgeNotificationSize? size;

  /// The text label to display in the badge.
  ///
  /// Typically a numeric count such as "5", or an overflow indicator such as
  /// "99+". An empty label shows a dot instead, as
  /// [StreamBadgeNotification.dot] does.
  final String label;

  /// An alternative label spoken by screen readers in place of [label].
  ///
  /// When null (the default), the visible [label] is announced as-is.
  /// Provide a longer or more descriptive string (e.g. `"5 unread"`) when
  /// the bare count would be ambiguous on its own.
  final String? semanticLabel;

  /// The widget below this widget in the tree.
  ///
  /// When provided, the badge is positioned relative to this child
  /// using a [Stack]. When null, only the badge is displayed.
  ///
  /// The badge ignores pointer events, so it never blocks taps meant for this
  /// child.
  final Widget? child;

  /// The alignment of the badge relative to [child].
  ///
  /// Only used when [child] is provided.
  /// Defaults to [AlignmentDirectional.topEnd].
  final AlignmentGeometry? alignment;

  /// The offset for fine-tuning badge position.
  ///
  /// Applied after [alignment] to adjust the badge's final position.
  /// Defaults to [Offset.zero].
  final Offset? offset;
}

/// The default implementation of [StreamBadgeNotification].
///
/// This widget renders the badge notification with theming support.
/// It's used as the default factory implementation in
/// [StreamComponentFactory].
///
/// See also:
///
///  * [StreamBadgeNotification], the public API widget.
///  * [StreamBadgeNotificationProps], which configures this widget.
class DefaultStreamBadgeNotification extends StatelessWidget {
  /// Creates a default badge notification with the given [props].
  const DefaultStreamBadgeNotification({super.key, required this.props});

  /// The properties that configure this badge notification.
  final StreamBadgeNotificationProps props;

  @override
  Widget build(BuildContext context) {
    final spacing = context.streamSpacing;
    final textTheme = context.streamTextTheme;

    final theme = context.streamBadgeNotificationTheme;
    final defaults = _StreamBadgeNotificationThemeDefaults(context);

    final effectiveSize = props.size ?? theme.size ?? defaults.size;
    final effectiveType = props.type ?? StreamBadgeNotificationType.primary;
    final effectiveTextColor = theme.textColor ?? defaults.textColor;
    final effectiveBorderColor = theme.borderColor ?? defaults.borderColor;
    final effectiveBackgroundColor = _resolveBackgroundColor(effectiveType, theme, defaults);

    final padding = _paddingForSize(effectiveSize, spacing);
    final textStyle = _textStyleForSize(effectiveSize, textTheme).copyWith(color: effectiveTextColor);

    final border = BorderSide(
      width: 2,
      color: effectiveBorderColor,
      strokeAlign: BorderSide.strokeAlignOutside,
    );

    final badge = switch (props.label) {
      '' => _buildDot(effectiveSize, effectiveBackgroundColor, border),
      _ => _buildCount(effectiveSize, effectiveBackgroundColor, border, padding, textStyle),
    };

    // If no child, just return the badge.
    if (props.child == null) return badge;

    // Otherwise, wrap in Stack like Badge.
    final effectiveAlignment = props.alignment ?? AlignmentDirectional.topEnd;
    final effectiveOffset = props.offset ?? Offset.zero;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        props.child!,
        Positioned.fill(
          child: IgnorePointer(
            child: FittedBox(
              fit: BoxFit.none,
              alignment: effectiveAlignment,
              child: Transform.translate(
                offset: effectiveOffset,
                child: badge,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // The dot keeps the badge's box and its border, so it lines up with a count
  // badge of the same size.
  Widget _buildDot(
    StreamBadgeNotificationSize size,
    Color backgroundColor,
    BorderSide border,
  ) {
    final dotSize = size.value / 2;

    return Semantics(
      label: props.semanticLabel,
      child: AnimatedContainer(
        width: size.value,
        height: size.value,
        alignment: Alignment.center,
        duration: kThemeChangeDuration,
        decoration: ShapeDecoration(
          shape: CircleBorder(side: border),
        ),
        child: AnimatedContainer(
          width: dotSize,
          height: dotSize,
          duration: kThemeChangeDuration,
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: const CircleBorder(),
          ),
        ),
      ),
    );
  }

  Widget _buildCount(
    StreamBadgeNotificationSize size,
    Color backgroundColor,
    BorderSide border,
    EdgeInsetsGeometry padding,
    TextStyle textStyle,
  ) {
    return IntrinsicWidth(
      child: AnimatedContainer(
        height: size.value,
        constraints: BoxConstraints(minWidth: size.value),
        padding: padding,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        duration: kThemeChangeDuration,
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: const StadiumBorder(),
        ),
        foregroundDecoration: ShapeDecoration(
          shape: StadiumBorder(side: border),
        ),
        child: DefaultTextStyle(
          style: textStyle,
          child: Text(props.label, semanticsLabel: props.semanticLabel),
        ),
      ),
    );
  }

  Color _resolveBackgroundColor(
    StreamBadgeNotificationType type,
    StreamBadgeNotificationThemeData theme,
    _StreamBadgeNotificationThemeDefaults defaults,
  ) => switch (type) {
    .primary => theme.primaryBackgroundColor ?? defaults.primaryBackgroundColor,
    .error => theme.errorBackgroundColor ?? defaults.errorBackgroundColor,
    .neutral => theme.neutralBackgroundColor ?? defaults.neutralBackgroundColor,
  };

  TextStyle _textStyleForSize(
    StreamBadgeNotificationSize size,
    StreamTextTheme textTheme,
  ) => switch (size) {
    .xs => textTheme.numericMd,
    .sm => textTheme.numericXl,
  };

  EdgeInsetsGeometry _paddingForSize(
    StreamBadgeNotificationSize size,
    StreamSpacing spacing,
  ) => switch (size) {
    .xs => EdgeInsets.symmetric(horizontal: spacing.xxs),
    .sm => EdgeInsets.symmetric(horizontal: spacing.xxs),
  };
}

class _StreamBadgeNotificationThemeDefaults extends StreamBadgeNotificationThemeData {
  _StreamBadgeNotificationThemeDefaults(this._context);

  final BuildContext _context;

  late final _colorScheme = _context.streamColorScheme;

  @override
  StreamBadgeNotificationSize get size => .sm;

  @override
  Color get primaryBackgroundColor => _colorScheme.accentPrimary;

  @override
  Color get errorBackgroundColor => _colorScheme.accentError;

  @override
  Color get neutralBackgroundColor => _colorScheme.accentNeutral;

  @override
  Color get textColor => _colorScheme.textOnAccent;

  @override
  Color get borderColor => _colorScheme.borderOnInverse;
}
