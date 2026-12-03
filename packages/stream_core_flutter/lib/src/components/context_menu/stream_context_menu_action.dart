import 'package:material_ui/material_ui.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_context_menu_action_theme.dart';
import '../../theme/primitives/stream_colors.dart';
import '../../theme/primitives/stream_radius.dart';
import '../../theme/primitives/stream_spacing.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/semantics/stream_text_theme.dart';
import '../../theme/stream_theme_extensions.dart';
import '../../utils/list_extensions.dart';
import 'stream_context_menu.dart';

/// A single action row in a [StreamContextMenu].
///
/// [StreamContextMenuAction] displays a tappable row with an optional [leading]
/// widget, a [label] widget, and an optional [trailing] widget. It supports
/// both normal and destructive styles.
///
/// The visual appearance adapts to interaction states (hover, pressed,
/// disabled, selected) and can be fully customized via
/// [StreamContextMenuActionTheme].
///
/// Each action carries a [value]. When tapped, the default implementation
/// closes the menu it is shown in: a menu shown from a [MenuAnchor] is
/// closed, and a menu that is the content of a popup route, such as a dialog,
/// is popped with that value so the caller can handle it. Set
/// [StreamContextMenuActionProps.closeOnActivate] to false to keep it open.
/// Use [enabled] to control whether the action is interactive (disabled actions
/// remain visible but are not tappable). An action with no [onTap] that does
/// not close its menu has nothing to do, so it is drawn as plain content: not
/// focusable, not a button, and without press feedback.
///
/// The type parameter [T] represents the type of [value] that will be returned
/// when the action is selected.
///
/// A typical use case is to pass a [Text] as the [label]. If the text may be
/// long, set [Text.overflow] to [TextOverflow.ellipsis] and [Text.maxLines]
/// to 1, as without it the text will wrap to the next line.
///
/// {@tool snippet}
///
/// Display a normal context menu action:
///
/// ```dart
/// StreamContextMenuAction(
///   value: 'reply',
///   label: Text('Reply'),
///   leading: Icon(Icons.reply),
/// )
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// Display a destructive context menu action:
///
/// ```dart
/// StreamContextMenuAction.destructive(
///   value: 'block',
///   label: Text('Block User'),
///   leading: Icon(Icons.block),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamContextMenu], which contains these actions.
///  * [StreamContextMenuSeparator], for visual dividers between actions.
///  * [StreamContextMenuActionTheme], for customizing action appearance.
class StreamContextMenuAction<T> extends StatelessWidget {
  /// Creates a context menu action.
  StreamContextMenuAction({
    super.key,
    T? value,
    required Widget label,
    VoidCallback? onTap,
    bool enabled = true,
    bool selected = false,
    Widget? leading,
    Widget? trailing,
    bool isDestructive = false,
    bool closeOnActivate = true,
  }) : props = .new(
         value: value,
         label: label,
         onTap: onTap,
         enabled: enabled,
         selected: selected,
         leading: leading,
         trailing: trailing,
         isDestructive: isDestructive,
         closeOnActivate: closeOnActivate,
       );

  /// Creates a destructive context menu action.
  ///
  /// Uses error/danger colors for text and icons, typically for
  /// actions like "Delete", "Block", or "Remove".
  ///
  /// {@tool snippet}
  ///
  /// ```dart
  /// StreamContextMenuAction.destructive(
  ///   value: 'block',
  ///   label: Text('Block User'),
  ///   leading: Icon(Icons.block),
  /// )
  /// ```
  /// {@end-tool}
  StreamContextMenuAction.destructive({
    super.key,
    T? value,
    required Widget label,
    VoidCallback? onTap,
    bool enabled = true,
    bool selected = false,
    Widget? leading,
    Widget? trailing,
    bool closeOnActivate = true,
  }) : props = .new(
         value: value,
         label: label,
         onTap: onTap,
         enabled: enabled,
         selected: selected,
         leading: leading,
         trailing: trailing,
         isDestructive: true,
         closeOnActivate: closeOnActivate,
       );

  /// Add a [StreamContextMenuSeparator] between each action in the given
  /// [items].
  ///
  /// If [items] is empty or contains a single element, no separators are
  /// added. The result can be passed directly to [StreamContextMenu.new]'s
  /// `children` parameter.
  ///
  /// {@tool snippet}
  ///
  /// ```dart
  /// StreamContextMenu(
  ///   children: StreamContextMenuAction.separated(
  ///     items: [
  ///       StreamContextMenuAction(label: Text('Reply')),
  ///       StreamContextMenuAction(label: Text('Copy')),
  ///       StreamContextMenuAction(label: Text('Delete')),
  ///     ],
  ///   ),
  /// )
  /// ```
  /// {@end-tool}
  ///
  /// See also:
  ///
  ///  * [StreamContextMenuSeparator], which you can use to obtain this effect
  ///    manually.
  static List<Widget> separated({
    required List<Widget> items,
  }) {
    return [
      for (final (index, child) in items.indexed) ...[
        if (index > 0) const StreamContextMenuSeparator(),
        child,
      ],
    ];
  }

  /// Flatten [sections] into a single list, inserting a
  /// [StreamContextMenuSeparator] between each non-empty section.
  ///
  /// Each section is an [Iterable] of widgets that belong together as a
  /// logical group. Empty sections are silently ignored so that no stray
  /// separators appear. The result can be passed directly to
  /// [StreamContextMenu.new]'s `children` parameter.
  ///
  /// {@tool snippet}
  ///
  /// ```dart
  /// StreamContextMenu(
  ///   children: StreamContextMenuAction.sectioned(
  ///     sections: [
  ///       [
  ///         StreamContextMenuAction(label: Text('Reply')),
  ///         StreamContextMenuAction(label: Text('Copy')),
  ///       ],
  ///       [
  ///         StreamContextMenuAction.destructive(
  ///           label: Text('Delete'),
  ///         ),
  ///       ],
  ///     ],
  ///   ),
  /// )
  /// ```
  /// {@end-tool}
  ///
  /// See also:
  ///
  ///  * [StreamContextMenuSeparator], which you can use to obtain this effect
  ///    manually.
  ///  * [separated], which inserts a separator between every action instead
  ///    of between groups.
  static List<Widget> sectioned({
    required Iterable<Iterable<Widget>> sections,
  }) {
    final nonEmptySections = sections.where((s) => s.isNotEmpty);
    return [
      for (final (index, section) in nonEmptySections.indexed) ...[
        if (index > 0) const StreamContextMenuSeparator(),
        ...section,
      ],
    ];
  }

  /// Partition [items] into non-destructive and destructive groups, then
  /// insert a [StreamContextMenuSeparator] between the two groups.
  ///
  /// Items whose [StreamContextMenuActionProps.isDestructive] is `false` form
  /// the leading section; destructive items form the trailing section.
  /// Under the hood this calls [sectioned] with the two groups.
  ///
  /// {@tool snippet}
  ///
  /// ```dart
  /// StreamContextMenu(
  ///   children: StreamContextMenuAction.partitioned(
  ///     items: actions,
  ///   ),
  /// )
  /// ```
  /// {@end-tool}
  ///
  /// See also:
  ///
  ///  * [sectioned], which lets you provide arbitrary section groupings.
  static List<Widget> partitioned<T>({
    required List<StreamContextMenuAction<T>> items,
  }) {
    final (normal, destructive) = items.partition((it) => !it.props.isDestructive);
    return sectioned(sections: [normal, destructive]);
  }

  /// The props controlling the appearance and behavior of this action.
  final StreamContextMenuActionProps<T> props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).contextMenuAction;
    if (builder != null) return builder(context, props);
    return DefaultStreamContextMenuAction(props: props);
  }
}

/// Properties for configuring a [StreamContextMenuAction].
///
/// This class holds all the configuration options for a context menu action,
/// including its visual representation, behavior, and an optional [value]
/// that is returned when the action is selected.
///
/// The type parameter [T] represents the type of [value].
///
/// See also:
///
///  * [StreamContextMenuAction], which uses these properties.
///  * [DefaultStreamContextMenuAction], the default implementation.
@immutable
class StreamContextMenuActionProps<T extends Object?> {
  /// Creates properties for a context menu action.
  const StreamContextMenuActionProps({
    this.value,
    required this.label,
    this.onTap,
    this.enabled = true,
    this.selected = false,
    this.leading,
    this.trailing,
    this.isDestructive = false,
    this.closeOnActivate = true,
  });

  /// The value the enclosing popup route, such as a dialog or a bottom sheet,
  /// is popped with when this action is tapped.
  ///
  /// Not returned when the action closes a menu shown from a [MenuAnchor], is
  /// outside a popup route, or has [closeOnActivate] set to false; only
  /// [onTap] fires.
  ///
  /// Consumers can also use this to find, remove, reorder, or replace specific
  /// actions when customizing a default list of context menu actions.
  final T? value;

  /// The label widget displayed on the action.
  ///
  /// Typically a [Text] widget. The label fills the available horizontal
  /// space, so text wrapping and overflow behavior are controlled by the
  /// consumer. If the text may be long, use [TextOverflow.ellipsis] on the
  /// [Text.overflow] property to truncate rather than wrap:
  ///
  /// ```dart
  /// StreamContextMenuAction(
  ///   label: Text('Very long label text', overflow: TextOverflow.ellipsis),
  /// )
  /// ```
  final Widget label;

  /// Called when the action is tapped.
  ///
  /// When [closeOnActivate] is true, this is called **after** the menu is
  /// closed, so that [onTap] can safely push a new route without conflicting
  /// with the closing menu.
  ///
  /// When null and [closeOnActivate] is false, the action has nothing to do
  /// and is drawn as plain content: it is not focusable, is not announced as a
  /// button, and shows no hover or press feedback. It keeps its enabled
  /// colors.
  final VoidCallback? onTap;

  /// Whether this action is interactive.
  ///
  /// When `false`, the action is visually styled as disabled and taps are
  /// ignored.
  ///
  /// Defaults to `true`.
  final bool enabled;

  /// Whether this action is the one currently in effect.
  ///
  /// When true, the action's style resolves with [WidgetState.selected], which
  /// the default [StreamContextMenuActionStyle.backgroundColor] fills with
  /// [StreamColorScheme.backgroundSelected]. It changes only the look; wrap the
  /// action in [Semantics] to announce the selection in the way that fits the
  /// row, such as `checked` for a choice.
  ///
  /// Defaults to `false`.
  final bool selected;

  /// An optional widget displayed before the label.
  ///
  /// Typically an [Icon] widget. The icon color and size are controlled by
  /// [StreamContextMenuActionStyle.foregroundColor] and
  /// [StreamContextMenuActionStyle.iconSize].
  final Widget? leading;

  /// An optional widget displayed after the label.
  ///
  /// Typically a chevron icon for sub-menu navigation, or a keyboard shortcut
  /// indicator.
  final Widget? trailing;

  /// Whether this action uses destructive (error/danger) styling.
  ///
  /// When true, the action uses [StreamColorScheme.accentError] for text and
  /// icon colors. Use [StreamContextMenuAction.destructive] for convenience.
  final bool isDestructive;

  /// Whether tapping this action closes the menu it is shown in.
  ///
  /// A menu shown from a [MenuAnchor] is closed, and a menu that is the content
  /// of a popup route, such as a dialog or a bottom sheet, is popped with
  /// [value]. When false, only [onTap] is called.
  ///
  /// Defaults to true.
  final bool closeOnActivate;
}

/// Default implementation of [StreamContextMenuAction].
///
/// Lays out the optional [StreamContextMenuActionProps.leading], the
/// [StreamContextMenuActionProps.label], and optional
/// [StreamContextMenuActionProps.trailing] in a horizontal row.
///
/// All visual properties are resolved from [StreamContextMenuActionTheme] with
/// fallback to sensible defaults, providing automatic state-based feedback
/// (hover, pressed, disabled, selected).
class DefaultStreamContextMenuAction<T> extends StatelessWidget {
  /// Creates a default context menu action.
  const DefaultStreamContextMenuAction({super.key, required this.props});

  /// The props controlling the appearance and behavior of this action.
  final StreamContextMenuActionProps<T> props;

  @override
  Widget build(BuildContext context) {
    final spacing = context.streamSpacing;
    final themeStyle = context.streamContextMenuActionTheme.style;
    final defaults = _ContextMenuActionThemeDefaults(context, isDestructive: props.isDestructive);

    final effectiveBackgroundColor = themeStyle?.backgroundColor ?? defaults.backgroundColor;
    final effectiveForegroundColor = themeStyle?.foregroundColor ?? defaults.foregroundColor;
    final effectiveOverlayColor = themeStyle?.overlayColor ?? defaults.overlayColor;
    final effectiveIconColor = themeStyle?.iconColor ?? defaults.iconColor;
    final effectiveTextStyle = themeStyle?.textStyle ?? defaults.textStyle;
    final effectiveIconSize = themeStyle?.iconSize ?? defaults.iconSize;
    final effectiveMinimumSize = themeStyle?.minimumSize ?? defaults.minimumSize;
    final effectiveMaximumSize = themeStyle?.maximumSize ?? defaults.maximumSize;
    final effectivePadding = themeStyle?.padding ?? defaults.padding;
    final effectiveShape = themeStyle?.shape ?? defaults.shape;
    final effectiveSide = themeStyle?.side ?? defaults.side;

    final content = Row(
      spacing: spacing.xs,
      mainAxisSize: MainAxisSize.min,
      children: [
        ?props.leading,
        Expanded(child: props.label),
        ?props.trailing,
      ],
    );

    if (props.enabled && props.onTap == null && !props.closeOnActivate) {
      return _InertContextMenuAction(
        states: {if (props.selected) WidgetState.selected},
        backgroundColor: effectiveBackgroundColor,
        foregroundColor: effectiveForegroundColor,
        iconColor: effectiveIconColor,
        textStyle: effectiveTextStyle,
        iconSize: effectiveIconSize,
        minimumSize: effectiveMinimumSize,
        maximumSize: effectiveMaximumSize,
        padding: effectivePadding,
        shape: effectiveShape,
        side: effectiveSide,
        child: content,
      );
    }

    void handleTap() {
      // Close the menu first so that onTap can safely push a new route
      // without conflicting with the closing menu.
      //
      // An open MenuAnchor around the action is the menu it is shown in. Its
      // controller is visible to the anchor's whole subtree, so a closed one
      // is skipped. Otherwise the action pops only when it is inside a popup
      // route (dialog, bottom sheet, etc.); when rendered inline there is no
      // route to dismiss, so only onTap fires.
      if (props.closeOnActivate) {
        if (MenuController.maybeOf(context) case final menu? when menu.isOpen) {
          menu.close();
        } else if (ModalRoute.of(context) is PopupRoute) {
          Navigator.pop<T>(context, props.value);
        }
      }

      props.onTap?.call();
    }

    final selected = props.selected;

    return TextButton(
      onPressed: props.enabled ? handleTap : null,
      style: ButtonStyle(
        tapTargetSize: .shrinkWrap,
        visualDensity: .standard,
        backgroundColor: _withSelected(effectiveBackgroundColor, selected),
        foregroundColor: _withSelected(effectiveForegroundColor, selected),
        overlayColor: _withSelected(effectiveOverlayColor, selected),
        iconColor: _withSelected(effectiveIconColor, selected),
        iconSize: _withSelected(effectiveIconSize, selected),
        textStyle: _withSelected(effectiveTextStyle, selected),
        minimumSize: _withSelected(effectiveMinimumSize, selected),
        maximumSize: _withSelected(effectiveMaximumSize, selected),
        padding: _withSelected(effectivePadding, selected),
        shape: _withSelected(effectiveShape, selected),
        side: _withSelected(effectiveSide, selected),
      ),
      child: content,
    );
  }
}

// [property], resolved as though [WidgetState.selected] were set when
// [selected] is true. [TextButton] has no selected state of its own.
WidgetStateProperty<T>? _withSelected<T>(WidgetStateProperty<T>? property, bool selected) {
  if (property == null || !selected) return property;
  return WidgetStateProperty.resolveWith((states) => property.resolve({...states, WidgetState.selected}));
}

// An action with nothing to do: laid out and styled like the button, but not
// focusable, not a button for screen readers, and without ink.
class _InertContextMenuAction extends StatelessWidget {
  const _InertContextMenuAction({
    required this.states,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.iconColor,
    required this.textStyle,
    required this.iconSize,
    required this.minimumSize,
    required this.maximumSize,
    required this.padding,
    required this.shape,
    required this.side,
    required this.child,
  });

  final Set<WidgetState> states;
  final WidgetStateProperty<Color?> backgroundColor;
  final WidgetStateProperty<Color?> foregroundColor;
  final WidgetStateProperty<Color?> iconColor;
  final WidgetStateProperty<TextStyle?> textStyle;
  final WidgetStateProperty<double?> iconSize;
  final WidgetStateProperty<Size?> minimumSize;
  final WidgetStateProperty<Size?> maximumSize;
  final WidgetStateProperty<EdgeInsetsGeometry?> padding;
  final WidgetStateProperty<OutlinedBorder?> shape;
  final WidgetStateProperty<BorderSide?> side;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final foreground = foregroundColor.resolve(states);
    final minimum = minimumSize.resolve(states) ?? Size.zero;
    final maximum = maximumSize.resolve(states) ?? Size.infinite;
    final resolvedShape = shape.resolve(states) ?? const RoundedRectangleBorder();
    final resolvedSide = side.resolve(states);

    return MergeSemantics(
      child: Semantics(
        container: true,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: backgroundColor.resolve(states),
            shape: resolvedSide == null ? resolvedShape : resolvedShape.copyWith(side: resolvedSide),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: minimum.width,
              minHeight: minimum.height,
              maxWidth: maximum.width,
              maxHeight: maximum.height,
            ),
            child: Padding(
              padding: padding.resolve(states) ?? EdgeInsets.zero,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: IconTheme.merge(
                  data: IconThemeData(color: iconColor.resolve(states) ?? foreground, size: iconSize.resolve(states)),
                  child: DefaultTextStyle.merge(
                    style: (textStyle.resolve(states) ?? const TextStyle()).copyWith(color: foreground),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Provides default values for [StreamContextMenuActionStyle] based on
// the current [StreamColorScheme].
class _ContextMenuActionThemeDefaults extends StreamContextMenuActionStyle {
  _ContextMenuActionThemeDefaults(this.context, {required this.isDestructive});

  final BuildContext context;
  final bool isDestructive;

  late final StreamColorScheme _colorScheme = context.streamColorScheme;
  late final StreamTextTheme _textTheme = context.streamTextTheme;
  late final StreamSpacing _spacing = context.streamSpacing;
  late final StreamRadius _radius = context.streamRadius;

  @override
  WidgetStateProperty<Color> get backgroundColor => WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) return _colorScheme.backgroundSelected;
    return StreamColors.transparent;
  });

  @override
  WidgetStateProperty<Color> get foregroundColor => WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return _colorScheme.textDisabled;
    return isDestructive ? _colorScheme.accentError : _colorScheme.textPrimary;
  });

  @override
  WidgetStateProperty<Color> get overlayColor => WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.pressed)) return _colorScheme.backgroundPressed;
    if (states.contains(WidgetState.hovered)) return _colorScheme.backgroundHover;
    return StreamColors.transparent;
  });

  @override
  WidgetStateProperty<TextStyle> get textStyle => WidgetStatePropertyAll(_textTheme.bodyEmphasis);

  @override
  WidgetStateProperty<Color> get iconColor => WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return _colorScheme.textDisabled;
    return isDestructive ? _colorScheme.accentError : _colorScheme.textSecondary;
  });

  @override
  WidgetStateProperty<double> get iconSize => const WidgetStatePropertyAll(20);

  @override
  WidgetStateProperty<Size> get minimumSize => const WidgetStatePropertyAll(Size(242, 40));

  @override
  WidgetStateProperty<Size> get maximumSize => const WidgetStatePropertyAll(Size.infinite);

  @override
  WidgetStateProperty<EdgeInsetsGeometry> get padding => WidgetStatePropertyAll(
    .symmetric(horizontal: _spacing.sm, vertical: _spacing.xs + _spacing.xxxs),
  );

  @override
  WidgetStateProperty<OutlinedBorder> get shape => WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: .all(_radius.md)),
  );

  @override
  WidgetStateProperty<BorderSide?> get side => WidgetStateBorderSide.resolveWith((states) {
    if (states.contains(WidgetState.focused)) return BorderSide(color: _colorScheme.borderFocus, width: 2);
    // Null keeps the side of the shape, so a themed shape keeps its border when unfocused.
    return null;
  });
}
