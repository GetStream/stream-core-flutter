import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

// Shared by the StreamAdaptiveMenuAnchor test files.

// An anchor over two sections, whose button reports the controller's open
// state.
class TestMenu extends StatelessWidget {
  const TestMenu({
    super.key,
    this.useSheet,
    this.onPicked,
    this.matchAnchorWidth = false,
    this.menuElevation,
    this.sections,
    this.onController,
    this.menuItemStyle,
    this.direction = VerticalDirection.down,
    this.alignmentOffset,
  });

  final StreamContextMenuActionStyle? menuItemStyle;
  final VerticalDirection direction;
  final Offset? alignmentOffset;
  final bool? useSheet;
  final ValueChanged<String>? onPicked;
  final bool matchAnchorWidth;
  final double? menuElevation;
  final List<StreamMenuSection>? sections;
  final ValueChanged<StreamAdaptiveMenuController>? onController;

  @override
  Widget build(BuildContext context) {
    StreamMenuEntry option(String label, {bool selected = false}) => StreamMenuEntry(
      label: label,
      selected: selected,
      onSelected: () => onPicked?.call(label),
    );

    return StreamAdaptiveMenuAnchor(
      title: 'Microphone',
      useSheet: useSheet,
      matchAnchorWidth: matchAnchorWidth,
      menuElevation: menuElevation,
      menuItemStyle: menuItemStyle,
      direction: direction,
      alignmentOffset: alignmentOffset,
      sections:
          sections ??
          [
            StreamMenuSection(
              heading: 'Microphone',
              entries: [
                option('MacBook Pro Microphone', selected: true),
                option('Jabra Evolve2 65'),
              ],
            ),
            StreamMenuSection(
              heading: 'Speaker',
              entries: [option('MacBook Pro Speakers', selected: true)],
            ),
          ],
      builder: (context, controller, child) {
        onController?.call(controller);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(controller.isOpen ? 'showing' : 'closed'),
            TextButton(onPressed: controller.toggle, child: const Text('open')),
          ],
        );
      },
    );
  }
}

// A MaterialApp on [platform] whose page is a Material, which the sheet's and
// the menu's rows draw their ink on.
class MenuTestApp extends StatelessWidget {
  const MenuTestApp({super.key, this.platform = TargetPlatform.android, required this.child});

  final TargetPlatform platform;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(platform: platform, extensions: [StreamTheme()]),
      home: Material(child: child),
    );
  }
}

// A MenuTestApp whose app-wide StreamTheme carries the given themes, which a
// sheet, being a route of its own, reads from the app.
class ThemedMenuTestApp extends StatelessWidget {
  const ThemedMenuTestApp({
    super.key,
    this.platform = TargetPlatform.android,
    this.listTileTheme,
    this.menuTheme,
    this.contextMenuAnchorTheme,
    required this.child,
  });

  final TargetPlatform platform;
  final StreamListTileThemeData? listTileTheme;
  final StreamAdaptiveMenuAnchorThemeData? menuTheme;
  final StreamContextMenuAnchorThemeData? contextMenuAnchorTheme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        platform: platform,
        extensions: [
          StreamTheme(
            listTileTheme: listTileTheme,
            adaptiveMenuAnchorTheme: menuTheme,
            contextMenuAnchorTheme: contextMenuAnchorTheme,
          ),
        ],
      ),
      home: Material(child: child),
    );
  }
}

// Opens the menu of the TestMenu under test.
Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
