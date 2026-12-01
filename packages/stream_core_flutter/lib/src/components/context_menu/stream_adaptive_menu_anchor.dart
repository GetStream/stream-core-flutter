import 'dart:async';

import 'package:flutter/material.dart';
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
class StreamMenuOption {
  /// Creates a menu option.
  const StreamMenuOption({
    required this.label,
    this.leading,
    this.trailing,
    this.selected,
    this.onSelected,
    this.closesMenu = true,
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

  /// Whether this is the option currently in effect.
  ///
  /// Null when the section is not a choice; the row then has no radio
  /// indicator and is not announced as checked.
  final bool? selected;

  /// Called when the user picks this option.
  ///
  /// The menu closes before this is called unless [closesMenu] is false. If
  /// null, the row cannot be pressed.
  final VoidCallback? onSelected;

  /// Whether picking this option closes the menu.
  ///
  /// Set it to false for a row whose state the menu shows, such as a toggle,
  /// so the user sees the change.
  final bool closesMenu;
}

/// Builds the body of a [StreamMenuSection] that is not a list of rows.
///
/// The [controller] lets the content close the menu, for example once a
/// reaction is sent.
typedef StreamMenuContentBuilder = Widget Function(BuildContext context, StreamAdaptiveMenuController controller);

/// A group of [StreamMenuOption]s, optionally under a [heading].
///
/// A section draws its [options] as rows, or its [content] in their place for
/// a group that is not a list, such as a row of emoji.
@immutable
@experimental
class StreamMenuSection {
  /// Creates a menu section.
  const StreamMenuSection({
    this.options = const [],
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
  final List<StreamMenuOption> options;

  /// The widget drawn in place of [options], for a group that is not a list of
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
  bool get isEmpty => content == null && options.isEmpty;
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
typedef StreamAdaptiveMenuAnchorBuilder =
    Widget Function(BuildContext context, StreamAdaptiveMenuController controller);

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
///       options: [
///         for (final device in devices)
///           StreamMenuOption(
///             label: device.label,
///             selected: device == selected,
///             onSelected: () => select(device),
///           ),
///       ],
///     ),
///   ],
///   builder: (context, controller) => StreamButton.icon(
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
    if (identical(oldWidget.props.sections, _props.sections)) return;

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

  void _select(StreamMenuOption option) {
    if (option.closesMenu) close();
    option.onSelected?.call();
  }

  Future<void> _openSheet() async {
    setState(() => _isOpen = true);
    // On a folded window, the sheet goes to the half the anchor is in.
    final box = context.findRenderObject() as RenderBox?;
    await showStreamSheet<void>(
      context: context,
      isDismissible: true,
      anchorPoint: box?.localToGlobal(box.size.center(Offset.zero)),
      builder: (context, scrollController) {
        _sheetRoute ??= ModalRoute.of(context);
        return ListenableBuilder(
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
        );
      },
    );
    _sheetRoute = null;
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_useSheet) return _props.builder(context, this);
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
                for (final option in section.options) _anchoredOption(option),
            ],
        ],
      ),
      builder: (context, _, _) => _props.builder(context, this),
    );
  }

  Widget _anchoredOption(StreamMenuOption option) {
    final onSelected = option.onSelected;

    return _withChoiceSemantics(
      option,
      StreamContextMenuAction<void>(
        // A row without onSelected has nothing to do, so it can't be pressed.
        closeOnActivate: onSelected != null && option.closesMenu,
        onTap: onSelected == null ? null : () => _select(option),
        selected: option.selected ?? false,
        leading: _leadingOf(option),
        trailing: option.trailing,
        label: Text(option.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

// A choice row is announced as a radio: checked, in a mutually exclusive group.
Widget _withChoiceSemantics(StreamMenuOption option, Widget row) {
  final selected = option.selected;
  if (selected == null) return row;

  return MergeSemantics(
    child: Semantics(checked: selected, inMutuallyExclusiveGroup: true, child: row),
  );
}

Widget? _leadingOf(StreamMenuOption option) {
  if (option.leading case final leading?) return leading;
  if (option.selected case final selected?) {
    return StreamRadioIndicator(selected: selected, size: StreamRadioButtonSize.sm);
  }
  return null;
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
  final ValueChanged<StreamMenuOption> onSelected;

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
                      for (final option in section.options)
                        Padding(
                          padding: effectivePadding,
                          child: _withChoiceSemantics(
                            option,
                            StreamListTile(
                              leading: _leadingOf(option),
                              title: Text(option.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: option.trailing,
                              selected: option.selected ?? false,
                              onTap: option.onSelected == null ? null : () => onSelected(option),
                            ),
                          ),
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

  // A 40 tall tile plus spacing.xxs above and below makes a 48 tall row.
  @override
  StreamListTileThemeData get sheetTileStyle => StreamListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: _spacing.sm, vertical: _spacing.xxs),
  );

  @override
  EdgeInsetsGeometry get sheetPadding => EdgeInsets.symmetric(horizontal: _spacing.xxs);
}
