import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_adaptive_menu_anchor_theme.dart';
import '../../theme/components/stream_context_menu_action_theme.dart';
import '../../theme/components/stream_context_menu_anchor_theme.dart';
import '../../theme/components/stream_context_menu_heading_theme.dart';
import '../../theme/components/stream_list_tile_theme.dart';
import '../../theme/components/stream_radio_button_theme.dart';
import '../../theme/stream_theme_extensions.dart';
import '../../utils/device_segmentation.dart';
import '../controls/stream_radio_button.dart';
import '../list/stream_list_tile.dart';
import '../sheet/stream_sheet.dart';
import '../toolbar/stream_sheet_header.dart';
import 'stream_context_menu.dart';
import 'stream_context_menu_action.dart';
import 'stream_context_menu_anchor.dart';
import 'stream_context_menu_heading.dart';

/// One row inside a [StreamMenuSection].
///
/// A row is a choice when [selected] is set, and can be picked when
/// [onSelected] is set. A device menu sets both; a list that only shows
/// something, such as the members of a group, sets neither.
@immutable
@experimental
class StreamMenuEntry {
  /// Creates a menu entry.
  const StreamMenuEntry({
    required this.label,
    this.leading,
    this.trailing,
    this.selected,
    this.onSelected,
    this.closeOnActivate = true,
  });

  /// The text of the row.
  final String label;

  /// The widget before the label.
  ///
  /// If null, defaults to a [StreamRadioIndicator] when [selected] is set, and
  /// to nothing otherwise.
  final Widget? leading;

  /// The widget at the end of the row.
  ///
  /// Typically a value the row reports, such as `On` beside a toggle or the
  /// resolution beside a quality picker.
  final Widget? trailing;

  /// Whether this is the entry currently in effect.
  ///
  /// Null when the section is not a choice; the row then has no radio
  /// indicator and is not announced as checked.
  final bool? selected;

  /// Called when the user picks this entry.
  ///
  /// The menu closes before this is called unless [closeOnActivate] is false.
  /// If null, the row cannot be pressed.
  final VoidCallback? onSelected;

  /// Whether picking this entry closes the menu.
  ///
  /// Set it to false for a row whose state the menu shows, such as a toggle,
  /// so the user sees the change. Defaults to true.
  final bool closeOnActivate;
}

/// Builds the body of a [StreamMenuSection] that is not a list of rows.
///
/// The [controller] lets the content close the menu, for example once a
/// reaction is sent.
typedef StreamMenuContentBuilder = Widget Function(BuildContext context, StreamAdaptiveMenuController controller);

/// A group of [StreamMenuEntry]s, optionally under a [heading].
///
/// A section draws its [entries] as rows, or its [content] in their place for
/// a group that is not a list, such as a row of emoji.
@immutable
@experimental
class StreamMenuSection {
  /// Creates a menu section.
  const StreamMenuSection({
    this.entries = const [],
    this.heading,
    this.content,
    this.collapsible = false,
    this.initiallyCollapsed = true,
  });

  /// The label above the group, such as "Microphone".
  ///
  /// If null, no heading is drawn.
  final String? heading;

  /// The rows in the group.
  final List<StreamMenuEntry> entries;

  /// The widget drawn in place of [entries], for a group that is not a list of
  /// rows.
  ///
  /// It sizes itself rather than taking the row metrics.
  final StreamMenuContentBuilder? content;

  /// Whether pressing the [heading] folds the section away.
  ///
  /// Ignored without a [heading].
  final bool collapsible;

  /// Whether a [collapsible] section starts folded away.
  ///
  /// Defaults to true.
  final bool initiallyCollapsed;

  /// Whether this section draws nothing.
  bool get isEmpty => content == null && entries.isEmpty;
}

/// Queries over a list of [StreamMenuSection]s.
@experimental
extension StreamMenuSections on Iterable<StreamMenuSection> {
  /// Whether any section has a row or content to show.
  bool get hasEntries => any((section) => !section.isEmpty);
}

/// Opens and closes the menu of a [StreamAdaptiveMenuAnchor].
///
/// The anchor passes it to its builder and to section content, and it works
/// the same for the anchored menu and the bottom sheet.
@experimental
abstract interface class StreamAdaptiveMenuController {
  /// Whether the menu is showing.
  bool get isOpen;

  /// Shows the menu.
  void open();

  /// Hides the menu.
  void close();

  /// Shows the menu if it is hidden, and hides it if it is showing.
  void toggle();
}

/// Builds the widget a [StreamAdaptiveMenuAnchor] opens its menu from.
///
/// The [child] is [StreamAdaptiveMenuAnchorProps.child], passed through so the
/// builder can reuse a subtree that does not depend on the [controller].
typedef StreamAdaptiveMenuAnchorBuilder =
    Widget Function(BuildContext context, StreamAdaptiveMenuController controller, Widget? child);

/// Presents [StreamMenuSection]s as an anchored context menu on desktop and
/// the web, and as a bottom sheet on Android and iOS.
///
/// The anchored menu is a [StreamContextMenuAnchor] of
/// [StreamContextMenuAction]s under [StreamContextMenuHeading]s, and the sheet
/// is a [showStreamSheet] of [StreamListTile]s under the same headings.
///
/// {@tool snippet}
///
/// A caret that opens a microphone picker:
///
/// ```dart
/// StreamAdaptiveMenuAnchor(
///   title: 'Microphone',
///   sections: [
///     StreamMenuSection(
///       heading: 'Microphone',
///       entries: [
///         for (final device in devices)
///           StreamMenuEntry(
///             label: device.label,
///             selected: device == selected,
///             onSelected: () => select(device),
///           ),
///       ],
///     ),
///   ],
///   builder: (context, controller, child) => StreamButton.icon(
///     icon: Icon(context.streamIcons.chevronDown),
///     onPressed: controller.toggle,
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamAdaptiveMenuAnchorTheme], for customizing the menus.
///  * [StreamContextMenuAnchorTheme], for customizing the anchored menu's rows
///    and headings.
///  * [StreamContextMenuAnchor], the anchored presentation on its own.
///  * [showStreamSheet], the sheet presentation on its own.
@experimental
class StreamAdaptiveMenuAnchor extends StatelessWidget {
  /// Creates an adaptive menu anchor.
  StreamAdaptiveMenuAnchor({
    super.key,
    required List<StreamMenuSection> sections,
    required StreamAdaptiveMenuAnchorBuilder builder,
    Widget? child,
    String? title,
    bool? useSheet,
    bool matchAnchorWidth = false,
    StreamContextMenuActionStyle? menuItemStyle,
    double? menuElevation,
    VerticalDirection direction = VerticalDirection.down,
    Offset? alignmentOffset,
  }) : props = .new(
         sections: sections,
         builder: builder,
         child: child,
         title: title,
         useSheet: useSheet,
         matchAnchorWidth: matchAnchorWidth,
         menuItemStyle: menuItemStyle,
         menuElevation: menuElevation,
         direction: direction,
         alignmentOffset: alignmentOffset,
       );

  /// The properties that configure this adaptive menu anchor.
  final StreamAdaptiveMenuAnchorProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).adaptiveMenuAnchor;
    if (builder != null) return builder(context, props);
    return DefaultStreamAdaptiveMenuAnchor(props: props);
  }
}

/// Properties for configuring a [StreamAdaptiveMenuAnchor].
///
/// This class holds all the configuration options for an adaptive menu
/// anchor, allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamAdaptiveMenuAnchor], which uses these properties.
///  * [DefaultStreamAdaptiveMenuAnchor], the default implementation.
@immutable
@experimental
class StreamAdaptiveMenuAnchorProps {
  /// Creates properties for an adaptive menu anchor.
  const StreamAdaptiveMenuAnchorProps({
    required this.sections,
    required this.builder,
    this.child,
    this.title,
    this.useSheet,
    this.matchAnchorWidth = false,
    this.menuItemStyle,
    this.menuElevation,
    this.direction = VerticalDirection.down,
    this.alignmentOffset,
  });

  /// The groups of choices the menu offers.
  final List<StreamMenuSection> sections;

  /// Builds the widget the menu is anchored to.
  final StreamAdaptiveMenuAnchorBuilder builder;

  /// A widget passed to [builder] as its `child`.
  ///
  /// If null, the builder gets null.
  final Widget? child;

  /// The title of the bottom sheet.
  ///
  /// The anchored menu does not show it.
  final String? title;

  /// Whether to present a bottom sheet instead of the anchored menu.
  ///
  /// If null, resolves from [StreamAdaptiveMenuAnchorThemeData.useSheet], and
  /// then defaults to the sheet on Android and iOS and the anchored menu on
  /// desktop and the web.
  final bool? useSheet;

  /// Whether the anchored menu is exactly as wide as its anchor.
  ///
  /// Only applies when the anchor has a bounded width. The bottom sheet is
  /// always full width.
  final bool matchAnchorWidth;

  /// The style of the anchored menu's rows.
  ///
  /// Merged over [StreamContextMenuAnchorThemeData.actionStyle]. The section
  /// headings take their minimum size and padding from it too. The bottom
  /// sheet's rows are [StreamListTile]s and ignore it.
  final StreamContextMenuActionStyle? menuItemStyle;

  /// The elevation of the anchored menu.
  ///
  /// If null, resolves from the [StreamContextMenu] theme. The bottom sheet
  /// ignores it.
  final double? menuElevation;

  /// The side of the anchor the anchored menu opens on.
  ///
  /// The menu still flips when there is no room. Give the anchor the same
  /// value if it points a caret at the menu. The bottom sheet ignores it.
  final VerticalDirection direction;

  /// The offset of the anchored menu from its anchor.
  ///
  /// If null, the menu opens [StreamAdaptiveMenuAnchorStyle.menuGap] away from
  /// the anchor, on the side [direction] names. The bottom sheet ignores it.
  final Offset? alignmentOffset;
}

/// The default implementation of [StreamAdaptiveMenuAnchor].
///
/// See also:
///
///  * [StreamAdaptiveMenuAnchor], the public API widget.
///  * [StreamAdaptiveMenuAnchorProps], which configures this widget.
@experimental
class DefaultStreamAdaptiveMenuAnchor extends StatefulWidget {
  /// Creates a default adaptive menu anchor with the given [props].
  const DefaultStreamAdaptiveMenuAnchor({super.key, required this.props});

  /// The properties that configure this adaptive menu anchor.
  final StreamAdaptiveMenuAnchorProps props;

  @override
  State<DefaultStreamAdaptiveMenuAnchor> createState() => _DefaultStreamAdaptiveMenuAnchorState();
}

class _DefaultStreamAdaptiveMenuAnchorState extends State<DefaultStreamAdaptiveMenuAnchor>
    implements StreamAdaptiveMenuController {
  StreamAdaptiveMenuAnchorProps get _props => widget.props;

  final _menuController = MenuController();
  var _isOpen = false;

  /// The open bottom sheet's route, if any.
  Route<void>? _sheetRoute;

  /// The folds the user chose, by heading, so they outlive rebuilt sections.
  final _toggled = <String, bool>{};

  /// Bumped when what the menu draws changes, to rebuild an open sheet.
  final _revision = ValueNotifier(0);

  @override
  void didUpdateWidget(DefaultStreamAdaptiveMenuAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An open sheet reads the props as it builds, so any change to them, such
    // as a new title or rows whose callbacks read new state, rebuilds it.
    if (_sheetRoute == null || identical(oldWidget.props, _props)) return;

    // The sheet is built elsewhere in the tree, so it is told after this frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _revision.value++;
    });
  }

  @override
  void dispose() {
    final route = _sheetRoute;
    _sheetRoute = null;
    if (route == null) {
      _revision.dispose();
    } else {
      // The navigator can't change while the tree is being finalized.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
        _revision.dispose();
      });
    }
    super.dispose();
  }

  bool _isCollapsed(StreamMenuSection section) {
    final heading = section.heading;
    if (!section.collapsible || heading == null) return false;

    return _toggled[heading] ?? section.initiallyCollapsed;
  }

  void _toggleCollapsed(StreamMenuSection section) {
    final heading = section.heading;
    if (heading == null || !mounted) return;

    final collapsed = _isCollapsed(section);
    setState(() => _toggled[heading] = !collapsed);
    _revision.value++;
  }

  @override
  bool get isOpen => _isOpen;

  @override
  void toggle() => _isOpen ? close() : open();

  @override
  void open() {
    if (_isOpen || !mounted) return;

    if (_useSheet) {
      unawaited(_openSheet());
    } else {
      _menuController.open();
    }
  }

  @override
  void close() {
    if (!_isOpen || !mounted) return;

    if (!_useSheet) return _menuController.close();

    final route = _sheetRoute;
    if (route == null || !route.isActive) return;
    if (route.isCurrent) {
      route.navigator?.pop();
    } else {
      // Something, such as a dialog, is above the sheet: leave it there.
      route.navigator?.removeRoute(route);
    }
  }

  bool get _useSheet => _props.useSheet ?? context.streamAdaptiveMenuAnchorTheme.useSheet ?? !isDesktopOrWeb(context);

  void _select(StreamMenuEntry entry) {
    if (entry.closeOnActivate) close();
    entry.onSelected?.call();
  }

  Future<void> _openSheet() async {
    setState(() => _isOpen = true);
    // On a folded window, the sheet goes to the half the anchor is in.
    final box = context.findRenderObject() as RenderBox?;
    final navigator = Navigator.of(context);
    final closed = showStreamSheet<void>(
      context: context,
      isDismissible: true,
      anchorPoint: box?.localToGlobal(box.size.center(Offset.zero)),
      builder: (context, scrollController) => ListenableBuilder(
        listenable: _revision,
        builder: (context, _) => _MenuSheet(
          title: _props.title,
          sections: _props.sections,
          scrollController: scrollController,
          controller: this,
          isCollapsed: _isCollapsed,
          onToggleCollapsed: _toggleCollapsed,
          onSelected: _select,
        ),
      ),
    );
    // showStreamSheet pushes the sheet synchronously, so it is the navigator's
    // top route now, before it first builds. Capturing it here lets close()
    // and dispose() reach a sheet that hasn't built yet. A predicate that
    // accepts the first route it sees pops nothing.
    navigator.popUntil((route) {
      _sheetRoute = route;
      return true;
    });
    await closed;
    _sheetRoute = null;
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_useSheet) return _props.builder(context, this, _props.child);
    if (!_props.matchAnchorWidth) return _anchored(context);

    return LayoutBuilder(
      builder: (context, constraints) => _anchored(
        context,
        width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
      ),
    );
  }

  Widget _anchored(BuildContext context, {double? width}) {
    final style = context.streamAdaptiveMenuAnchorTheme.style;
    final defaults = _StreamAdaptiveMenuAnchorStyleDefaults(context);
    final effectiveMenuGap = style?.menuGap ?? defaults.menuGap;

    return StreamContextMenuAnchor(
      controller: _menuController,
      alignmentOffset:
          _props.alignmentOffset ??
          switch (_props.direction) {
            VerticalDirection.down => Offset(0, effectiveMenuGap),
            VerticalDirection.up => Offset(0, -effectiveMenuGap),
          },
      actionStyle: _props.menuItemStyle,
      elevation: _props.menuElevation,
      // A tight width, because the menu otherwise sizes to its content.
      constraints: switch (width) {
        final width? =>
          (context.streamContextMenuAnchorTheme.constraints ?? StreamContextMenuAnchor.defaultConstraints).copyWith(
            minWidth: width,
            maxWidth: width,
          ),
        null => null,
      },
      onOpen: () => setState(() => _isOpen = true),
      onClose: () {
        if (mounted) setState(() => _isOpen = false);
      },
      menuChildren: StreamContextMenuAction.sectioned(
        sections: [
          for (final section in _props.sections)
            [
              if (!section.isEmpty)
                if (section.heading case final heading?)
                  _sectionHeading(
                    context,
                    label: heading,
                    collapsible: section.collapsible,
                    collapsed: _isCollapsed(section),
                    onToggle: () => _toggleCollapsed(section),
                  ),
              if (!_isCollapsed(section))
                if (section.content case final content?) content(context, this),
              if (!_isCollapsed(section))
                for (final entry in section.entries) _anchoredEntry(entry),
            ],
        ],
      ),
      builder: (context, _, _) => _props.builder(context, this, _props.child),
    );
  }

  Widget _anchoredEntry(StreamMenuEntry entry) {
    final onSelected = entry.onSelected;

    return _withChoiceSemantics(
      entry,
      StreamContextMenuAction<void>(
        // A row without onSelected has nothing to do, so it can't be pressed.
        closeOnActivate: onSelected != null && entry.closeOnActivate,
        onTap: onSelected == null ? null : () => _select(entry),
        selected: entry.selected ?? false,
        leading: _leadingOf(entry, radioSize: StreamRadioButtonSize.sm),
        trailing: entry.trailing,
        label: Text(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

// A choice row is announced as a radio: checked, in a mutually exclusive group.
Widget _withChoiceSemantics(StreamMenuEntry entry, Widget row) {
  final selected = entry.selected;
  if (selected == null) return row;

  return MergeSemantics(
    child: Semantics(checked: selected, inMutuallyExclusiveGroup: true, child: row),
  );
}

// The radio is the size of the row's icon slot: 16 in the anchored menu and
// 20 in the sheet.
Widget? _leadingOf(StreamMenuEntry entry, {required StreamRadioButtonSize radioSize}) {
  if (entry.leading case final leading?) return leading;
  if (entry.selected case final selected?) {
    return StreamRadioIndicator(selected: selected, size: radioSize);
  }
  return null;
}

// Styles [tile] as selected without announcing it: a choice announces
// `checked` instead, and the tile's own `selected` would add a second state.
Widget _styledAsSelected(BuildContext context, Widget tile) {
  final theme = context.streamListTileTheme;

  WidgetStateProperty<Color?>? asSelected(WidgetStateProperty<Color?>? property) {
    if (property == null) return null;
    return WidgetStateProperty.resolveWith((states) => property.resolve({...states, WidgetState.selected}));
  }

  return StreamListTileTheme(
    data: theme.copyWith(
      titleColor: asSelected(theme.titleColor),
      subtitleColor: asSelected(theme.subtitleColor),
      descriptionColor: asSelected(theme.descriptionColor),
      iconColor: asSelected(theme.iconColor),
      overlayColor: asSelected(theme.overlayColor),
      backgroundColor:
          asSelected(theme.backgroundColor) ?? WidgetStatePropertyAll(context.streamColorScheme.backgroundSelected),
    ),
    child: tile,
  );
}

Widget _sectionHeading(
  BuildContext context, {
  required String label,
  required bool collapsible,
  required bool collapsed,
  required VoidCallback onToggle,
}) {
  if (!collapsible) return StreamContextMenuHeading(label: Text(label));

  final icons = context.streamIcons;

  return StreamContextMenuHeading(
    label: Text(label),
    trailing: Icon(collapsed ? icons.chevronDown : icons.chevronUp),
    isExpanded: !collapsed,
    onTap: onToggle,
  );
}

// The sheet presentation of a [StreamAdaptiveMenuAnchor].
class _MenuSheet extends StatelessWidget {
  const _MenuSheet({
    required this.title,
    required this.sections,
    required this.scrollController,
    required this.controller,
    required this.isCollapsed,
    required this.onToggleCollapsed,
    required this.onSelected,
  });

  final String? title;
  final List<StreamMenuSection> sections;
  final ScrollController scrollController;
  final StreamAdaptiveMenuController controller;
  final bool Function(StreamMenuSection) isCollapsed;
  final ValueChanged<StreamMenuSection> onToggleCollapsed;
  final ValueChanged<StreamMenuEntry> onSelected;

  Widget _sheetTile(StreamMenuEntry entry) {
    final tile = StreamListTile(
      leading: _leadingOf(entry, radioSize: StreamRadioButtonSize.md),
      title: Text(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: entry.trailing,
      onTap: entry.onSelected == null ? null : () => onSelected(entry),
    );

    if (entry.selected != true) return tile;
    // Below the sheet's own list tile theme, which the selected style builds on.
    return Builder(builder: (context) => _styledAsSelected(context, tile));
  }

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final style = context.streamAdaptiveMenuAnchorTheme.style;
    final defaults = _StreamAdaptiveMenuAnchorStyleDefaults(context);

    final tileTheme = defaults.sheetTileStyle.merge(style?.sheetTileStyle);
    final effectivePadding = style?.sheetPadding ?? defaults.sheetPadding;

    // Headings are inset like the list tiles under them.
    final tilePadding = tileTheme.contentPadding?.resolve(Directionality.of(context));
    final headingStyle = (context.streamContextMenuHeadingTheme.style ?? const StreamContextMenuHeadingStyle())
        .merge(
          StreamContextMenuHeadingStyle(
            padding: switch (tilePadding) {
              final padding? => WidgetStatePropertyAll(EdgeInsets.only(left: padding.left, right: padding.right)),
              null => null,
            },
          ),
        )
        .merge(style?.sheetHeadingStyle);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) StreamSheetHeader(title: Text(title)),
        Flexible(
          child: StreamListTileTheme(
            data: tileTheme,
            child: StreamContextMenuHeadingTheme(
              data: StreamContextMenuHeadingThemeData(style: headingStyle),
              child: ListView(
                controller: scrollController,
                shrinkWrap: true,
                children: [
                  for (final section in sections) ...[
                    if (!section.isEmpty)
                      if (section.heading case final heading?)
                        Padding(
                          padding: effectivePadding,
                          child: _sectionHeading(
                            context,
                            label: heading,
                            collapsible: section.collapsible,
                            collapsed: isCollapsed(section),
                            onToggle: () => onToggleCollapsed(section),
                          ),
                        ),
                    if (!isCollapsed(section))
                      if (section.content case final content?)
                        Padding(padding: effectivePadding, child: content(context, controller)),
                    if (!isCollapsed(section))
                      for (final entry in section.entries)
                        Padding(
                          padding: effectivePadding,
                          child: _withChoiceSemantics(entry, _sheetTile(entry)),
                        ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Default values for [StreamAdaptiveMenuAnchorStyle], resolved from the
// current color scheme and spacing.
class _StreamAdaptiveMenuAnchorStyleDefaults extends StreamAdaptiveMenuAnchorStyle {
  _StreamAdaptiveMenuAnchorStyleDefaults(this.context);

  final BuildContext context;

  late final _spacing = context.streamSpacing;

  @override
  double get menuGap => _spacing.xs;

  // The list tile's default padding around its 32 minimum makes a 48 tall
  // row; setting it here keeps the rows 48 under an app list tile theme.
  @override
  StreamListTileThemeData get sheetTileStyle => StreamListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: _spacing.sm, vertical: _spacing.xs),
  );

  @override
  EdgeInsetsGeometry get sheetPadding => EdgeInsets.symmetric(horizontal: _spacing.xxs);
}
