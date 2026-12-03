import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

import 'adaptive_menu_anchor_harness.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    final name = platform.name;

    testWidgets('opening twice presents one menu on $name', (tester) async {
      late StreamAdaptiveMenuController controller;

      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: TestMenu(onController: (it) => controller = it),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      controller.close();
      await tester.pumpAndSettle();

      expect(find.byType(StreamListTile), findsNothing);
      expect(find.byType(StreamContextMenuAction<void>), findsNothing);
    });

    testWidgets('closing while closed leaves the page on $name', (tester) async {
      late StreamAdaptiveMenuController controller;

      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: TestMenu(onController: (it) => controller = it),
        ),
      );

      controller.close();
      await tester.pumpAndSettle();

      expect(find.text('open'), findsOneWidget);
    });
  }

  testWidgets('close removes the sheet and leaves a dialog opened from it', (tester) async {
    late StreamAdaptiveMenuController controller;

    await tester.pumpWidget(
      MenuTestApp(
        child: TestMenu(
          onController: (it) => controller = it,
          sections: [
            StreamMenuSection(
              content: (context, _) => TextButton(
                onPressed: () => showDialog<void>(context: context, builder: (_) => const Text('dialog')),
                child: const Text('more'),
              ),
            ),
          ],
        ),
      ),
    );
    await openMenu(tester);
    await tester.tap(find.text('more'));
    await tester.pumpAndSettle();

    controller.close();
    await tester.pumpAndSettle();

    expect(find.text('dialog'), findsOneWidget);
    expect(find.text('more'), findsNothing);
  });

  testWidgets('removing the anchor removes its open sheet', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));
    await openMenu(tester);

    await tester.pumpWidget(const MenuTestApp(child: SizedBox()));
    await tester.pumpAndSettle();

    expect(find.byType(StreamListTile), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('close right after open, before the sheet builds, leaves no sheet', (tester) async {
    late StreamAdaptiveMenuController controller;
    await tester.pumpWidget(MenuTestApp(child: TestMenu(onController: (c) => controller = c)));

    controller
      ..open()
      ..close();
    await tester.pumpAndSettle();

    expect(find.byType(StreamListTile), findsNothing);
    expect(controller.isOpen, isFalse);
  });

  testWidgets('removing the anchor before its sheet builds removes the sheet', (tester) async {
    late StreamAdaptiveMenuController controller;
    await tester.pumpWidget(MenuTestApp(child: TestMenu(onController: (c) => controller = c)));

    controller.open();
    await tester.pumpWidget(const MenuTestApp(child: SizedBox()));
    await tester.pumpAndSettle();

    expect(find.byType(StreamListTile), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an open sheet follows a new title', (tester) async {
    late StateSetter setTitle;
    var title = 'Microphone';
    await tester.pumpWidget(
      MenuTestApp(
        child: StatefulBuilder(
          builder: (context, setState) {
            setTitle = setState;
            return StreamAdaptiveMenuAnchor(
              title: title,
              sections: const [
                StreamMenuSection(entries: [StreamMenuEntry(label: 'MacBook Pro Microphone')]),
              ],
              builder: (context, controller, child) =>
                  TextButton(onPressed: controller.toggle, child: const Text('open')),
            );
          },
        ),
      ),
    );
    await openMenu(tester);
    expect(find.text('Microphone'), findsOneWidget);

    setTitle(() => title = 'Camera');
    await tester.pumpAndSettle();

    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Microphone'), findsNothing);
  });

  testWidgets('arrow down from the anchor focuses the first anchored row', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await _openWithKeyboard(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    expect(_isInRow(tester, FocusManager.instance.primaryFocus, 'MacBook Pro Microphone'), isTrue);
  });

  testWidgets('arrow down moves to the next anchored row', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await _openWithKeyboard(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    expect(_isInRow(tester, FocusManager.instance.primaryFocus, 'Jabra Evolve2 65'), isTrue);
  });

  testWidgets('Escape closes the anchored menu', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await _openWithKeyboard(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byType(StreamContextMenuAction<void>), findsNothing);
  });

  testWidgets('Escape returns focus to the anchor', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await _openWithKeyboard(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(
      _isUnder(FocusManager.instance.primaryFocus, tester.element(find.widgetWithText(TextButton, 'open'))),
      isTrue,
    );
  });
}

// Focuses the anchor's button with Tab and opens the menu with Enter.
Future<void> _openWithKeyboard(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

// Whether [node] is focus inside the anchored row labelled [label].
bool _isInRow(WidgetTester tester, FocusNode? node, String label) {
  final row = tester.element(find.widgetWithText(StreamContextMenuAction<void>, label));
  return _isUnder(node, row);
}

// Whether [node]'s context is [ancestor] or below it.
bool _isUnder(FocusNode? node, Element ancestor) {
  final context = node?.context;
  if (context == null) return false;
  if (context == ancestor) return true;

  var found = false;
  context.visitAncestorElements((element) {
    found = element == ancestor;
    return !found;
  });
  return found;
}
