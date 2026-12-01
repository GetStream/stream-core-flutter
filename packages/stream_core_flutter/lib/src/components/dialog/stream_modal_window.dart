import 'package:flutter/material.dart';
import 'package:meta/meta.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_adaptive_menu_anchor_theme.dart';
import '../../theme/components/stream_list_tile_theme.dart';
import '../../theme/components/stream_modal_dialog_theme.dart';
import '../../theme/components/stream_modal_window_theme.dart';
import '../../theme/primitives/stream_spacing.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/stream_theme_extensions.dart';
import '../context_menu/stream_adaptive_menu_anchor.dart';
import '../list/stream_list_tile.dart';
import 'internal/stream_modal_parts.dart';
import 'stream_modal_dialog.dart';
import 'stream_modal_dialog_header.dart';

/// A modal window with a sidebar of tabs, showing one tab at a time.
///
/// The sidebar at the start edge lists the tabs, and the rest of the window
/// shows the selected tab under a header with its label and a close button.
///
/// Pass it to [showStreamModalDialog], which supplies the scrim:
///
/// {@tool snippet}
///
/// ```dart
/// showStreamModalDialog<void>(
///   context: context,
///   builder: (context) => StreamModalWindow(
///     tabs: [
///       StreamModalWindowTab(
///         icon: Icon(context.streamIcons.settings),
///         label: const Text('General'),
///         builder: (context) => const GeneralSettings(),
///       ),
///       StreamModalWindowTab(
///         icon: Icon(context.streamIcons.bell),
///         label: const Text('Notifications'),
///         builder: (context) => const NotificationSettings(),
///       ),
///     ],
///   ),
/// );
/// ```
/// {@end-tool}
///
/// The window takes the whole of its `constraints`, so switching tabs never
/// changes its size. The selected tab is drawn in a scroll view.
///
/// The window shares its surface with [StreamModalDialog] and draws a
/// [StreamModalDialogHeader], so [StreamModalDialogTheme] themes those.
/// [StreamModalWindowTheme] themes the sidebar and the content area.
///
/// A [StreamAdaptiveMenuAnchor] in a tab opens its anchored menu on every
/// platform rather than a bottom sheet. Wrap the tab's content in a
/// [StreamAdaptiveMenuAnchorTheme] that sets
/// [StreamAdaptiveMenuAnchorThemeData.useSheet] to change that.
///
/// When the window is narrower than 560, the sidebar shows only the tabs'
/// icons, each with its tab's [StreamModalWindowTab.tooltip].
///
/// See also:
///
///  * [showStreamModalDialog], which shows the window over a scrim.
///  * [StreamModalWindowTheme], for customizing the window's appearance.
///  * [StreamModalDialog], a modal with a single body instead of tabs.
@experimental
class StreamModalWindow extends StatelessWidget {
  /// Creates a modal window.
  StreamModalWindow({
    super.key,
    required List<StreamModalWindowTab> tabs,
    int initialIndex = 0,
    ValueChanged<int>? onTabChanged,
    bool showCloseButton = true,
    VoidCallback? onClose,
    BoxConstraints? constraints,
    String? semanticLabel,
  }) : assert(tabs.isNotEmpty, 'A modal window needs at least one tab.'),
       assert(
         initialIndex >= 0 && initialIndex < tabs.length,
         'initialIndex must be the index of one of the tabs.',
       ),
       props = .new(
         tabs: tabs,
         initialIndex: initialIndex,
         onTabChanged: onTabChanged,
         showCloseButton: showCloseButton,
         onClose: onClose,
         constraints: constraints,
         semanticLabel: semanticLabel,
       );

  /// The properties that configure this modal window.
  final StreamModalWindowProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).modalWindow;
    if (builder != null) return builder(context, props);
    return DefaultStreamModalWindow(props: props);
  }
}

/// One tab of a [StreamModalWindow].
@experimental
@immutable
class StreamModalWindowTab {
  /// Creates a tab.
  const StreamModalWindowTab({
    required this.icon,
    required this.label,
    required this.builder,
    this.tooltip,
  });

  /// The icon drawn before [label] in the sidebar.
  ///
  /// A collapsed sidebar shows only the icon.
  final Widget icon;

  /// The tab's name, shown in the sidebar and as the header title.
  ///
  /// Typically a [Text].
  final Widget label;

  /// The tooltip a collapsed sidebar shows on the tab's icon.
  ///
  /// Defaults to the text of [label] when it is a [Text]. Without either, the
  /// icon has no tooltip.
  final String? tooltip;

  /// Builds the tab's content.
  ///
  /// Runs inside the window, and only while the tab is selected: selecting
  /// the tab again builds it again. The content is placed in a scroll view,
  /// so it should size itself to what it shows.
  final WidgetBuilder builder;
}

/// Properties for configuring a [StreamModalWindow].
///
/// This class holds all the configuration options for a modal window,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamModalWindow], which uses these properties.
///  * [DefaultStreamModalWindow], the default implementation.
@experimental
@immutable
class StreamModalWindowProps {
  /// Creates properties for a modal window.
  const StreamModalWindowProps({
    required this.tabs,
    this.initialIndex = 0,
    this.onTabChanged,
    this.showCloseButton = true,
    this.onClose,
    this.constraints,
    this.semanticLabel,
  });

  /// The tabs, in the order the sidebar lists them.
  ///
  /// Must not be empty.
  final List<StreamModalWindowTab> tabs;

  /// The index of the tab selected when the window opens.
  ///
  /// Must be the index of one of the [tabs].
  final int initialIndex;

  /// Called with the tab's index when the user selects a different tab.
  ///
  /// Only the user's selections are reported. When [tabs] shrinks past the
  /// selected tab, the window selects the last tab left without calling it.
  final ValueChanged<int>? onTabChanged;

  /// Whether the header draws a close button.
  final bool showCloseButton;

  /// Called when the close button is pressed.
  ///
  /// If null, the close button pops the window.
  final VoidCallback? onClose;

  /// The bounds of the window.
  ///
  /// The window fills them. Defaults to
  /// [StreamModalDialogThemeData.constraints], and then to
  /// [StreamModalDialog.defaultConstraints].
  final BoxConstraints? constraints;

  /// The name screen readers announce when the window opens.
  ///
  /// When null, the header's title, which is the selected tab's label, names
  /// the window.
  final String? semanticLabel;
}

/// The default implementation of [StreamModalWindow].
///
/// See also:
///
///  * [StreamModalWindow], the public API widget.
///  * [StreamModalWindowProps], which configures this widget.
@experimental
class DefaultStreamModalWindow extends StatefulWidget {
  /// Creates a default modal window with the given [props].
  const DefaultStreamModalWindow({super.key, required this.props});

  /// The properties that configure this modal window.
  final StreamModalWindowProps props;

  @override
  State<DefaultStreamModalWindow> createState() => _DefaultStreamModalWindowState();
}

const double _kCollapseBelowWidth = 560;
const double _kNavItemIconSize = 16;

class _DefaultStreamModalWindowState extends State<DefaultStreamModalWindow> {
  late int _selectedIndex = _clamp(widget.props.initialIndex);

  int _clamp(int index) => index.clamp(0, widget.props.tabs.length - 1);

  @override
  void didUpdateWidget(DefaultStreamModalWindow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selectedIndex = _clamp(_selectedIndex);
  }

  void _select(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    widget.props.onTabChanged?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final props = widget.props;
    final style = context.streamModalWindowTheme.style;
    final defaults = _StreamModalWindowStyleDefaults(context);
    final tab = props.tabs[_selectedIndex];

    final effectiveSidebarWidth = style?.sidebarWidth ?? defaults.sidebarWidth;
    final effectiveSidebarBackgroundColor = style?.sidebarBackgroundColor ?? defaults.sidebarBackgroundColor;
    final effectiveSidebarBorderColor = style?.sidebarBorderColor ?? defaults.sidebarBorderColor;
    final effectiveSidebarPadding = style?.sidebarPadding ?? defaults.sidebarPadding;
    final effectiveNavItemStyle = StreamListTileTheme.of(
      context,
    ).merge(defaults.navItemStyle).merge(style?.navItemStyle);
    final effectiveContentPadding = style?.contentPadding ?? defaults.contentPadding;
    final label = props.semanticLabel;

    Widget window = StreamModalSurface(
      constraints: props.constraints,
      child: SizedBox.expand(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final collapsed = constraints.maxWidth < _kCollapseBelowWidth;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Sidebar(
                  tabs: props.tabs,
                  selectedIndex: _selectedIndex,
                  collapsed: collapsed,
                  width: effectiveSidebarWidth,
                  backgroundColor: effectiveSidebarBackgroundColor,
                  borderColor: effectiveSidebarBorderColor,
                  padding: effectiveSidebarPadding,
                  navItemStyle: effectiveNavItemStyle,
                  onSelected: _select,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StreamModalHeaderScope(
                        titleNamesRoute: label == null,
                        child: StreamModalDialogHeader(
                          title: tab.label,
                          showCloseButton: props.showCloseButton,
                          onClose: props.onClose,
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          key: ValueKey(_selectedIndex),
                          padding: effectiveContentPadding,
                          child: StreamAdaptiveMenuAnchorTheme(
                            data: StreamAdaptiveMenuAnchorTheme.of(context).merge(
                              const StreamAdaptiveMenuAnchorThemeData(useSheet: false),
                            ),
                            child: Builder(builder: tab.builder),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

    if (label != null) {
      window = Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        namesRoute: true,
        label: label,
        child: window,
      );
    }

    return window;
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.tabs,
    required this.selectedIndex,
    required this.collapsed,
    required this.width,
    required this.backgroundColor,
    required this.borderColor,
    required this.padding,
    required this.navItemStyle,
    required this.onSelected,
  });

  final List<StreamModalWindowTab> tabs;
  final int selectedIndex;
  final bool collapsed;
  final double width;
  final Color backgroundColor;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final StreamListTileThemeData navItemStyle;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: BorderDirectional(end: BorderSide(color: borderColor)),
      ),
      // The rows paint their selected fill as ink, on the nearest Material.
      child: Material(
        color: backgroundColor,
        child: SizedBox(
          width: collapsed ? null : width,
          child: StreamListTileTheme(
            data: navItemStyle,
            child: FocusTraversalGroup(
              child: SingleChildScrollView(
                padding: padding,
                child: Column(
                  crossAxisAlignment: collapsed ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
                  spacing: context.streamSpacing.xxs,
                  children: [
                    for (final (index, tab) in tabs.indexed)
                      _NavItem(
                        tab: tab,
                        selected: index == selectedIndex,
                        collapsed: collapsed,
                        indexLabel: localizations.tabLabel(tabIndex: index + 1, tabCount: tabs.length),
                        onTap: () => onSelected(index),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.collapsed,
    required this.indexLabel,
    required this.onTap,
  });

  final StreamModalWindowTab tab;
  final bool selected;
  final bool collapsed;
  final String indexLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.merge(
      data: const IconThemeData(size: _kNavItemIconSize),
      child: tab.icon,
    );

    final Widget tile;
    if (collapsed) {
      tile = IntrinsicWidth(
        child: StreamListTile(
          selected: selected,
          onTap: onTap,
          // The label is not drawn, but is still read out.
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              SizedBox.shrink(child: Visibility.maintain(visible: false, child: tab.label)),
            ],
          ),
        ),
      );
    } else {
      tile = StreamListTile(
        selected: selected,
        onTap: onTap,
        // With the tile's own gap, the design's 12 between icon and label.
        leading: Padding(
          padding: EdgeInsetsDirectional.only(end: context.streamSpacing.xxs),
          child: icon,
        ),
        title: DefaultTextStyle.merge(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: tab.label,
        ),
      );
    }

    final item = MergeSemantics(
      child: Stack(
        children: [
          tile,
          Semantics(label: indexLabel),
        ],
      ),
    );

    final tooltip = switch (tab) {
      StreamModalWindowTab(:final tooltip?) => tooltip,
      StreamModalWindowTab(label: Text(:final data?)) => data,
      _ => null,
    };
    if (collapsed && tooltip != null) {
      return Tooltip(message: tooltip, excludeFromSemantics: true, child: item);
    }
    return item;
  }
}

class _StreamModalWindowStyleDefaults extends StreamModalWindowStyle {
  _StreamModalWindowStyleDefaults(this._context);

  final BuildContext _context;

  late final StreamColorScheme _colorScheme = _context.streamColorScheme;
  late final StreamSpacing _spacing = _context.streamSpacing;
  late final StreamModalDialogThemeData _dialogTheme = resolveStreamModalDialogTheme(_context);

  @override
  double get sidebarWidth => 200;

  @override
  Color get sidebarBackgroundColor => _dialogTheme.backgroundColor!;

  @override
  Color get sidebarBorderColor => _colorScheme.borderSubtle;

  @override
  EdgeInsetsGeometry get sidebarPadding => EdgeInsets.all(_spacing.xs);

  @override
  StreamListTileThemeData get navItemStyle => StreamListTileThemeData(
    titleTextStyle: _context.streamTextTheme.captionDefault,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(_context.streamRadius.md)),
    contentPadding: EdgeInsets.symmetric(horizontal: _spacing.sm, vertical: _spacing.xs),
    minTileHeight: 20,
  );

  @override
  EdgeInsetsGeometry get contentPadding => _dialogTheme.contentPadding!;
}
