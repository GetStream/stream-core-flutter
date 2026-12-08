import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

import 'adaptive_menu_anchor_harness.dart';

void main() {
  testWidgets('the context menu anchor theme actionStyle reaches the anchored rows', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        platform: .macOS,
        contextMenuAnchorTheme: StreamContextMenuAnchorThemeData(
          actionStyle: StreamContextMenuActionStyle(minimumSize: WidgetStatePropertyAll(Size(200, 48))),
        ),
        child: TestMenu(),
      ),
    );
    await openMenu(tester);

    expect(tester.getSize(find.byType(StreamContextMenuAction<void>).first).height, 48);
  });

  testWidgets('the menuItemStyle prop wins over the context menu anchor theme', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        platform: .macOS,
        contextMenuAnchorTheme: StreamContextMenuAnchorThemeData(
          actionStyle: StreamContextMenuActionStyle(minimumSize: WidgetStatePropertyAll(Size(200, 48))),
        ),
        child: TestMenu(
          menuItemStyle: StreamContextMenuActionStyle(minimumSize: WidgetStatePropertyAll(Size(200, 56))),
        ),
      ),
    );
    await openMenu(tester);

    expect(tester.getSize(find.byType(StreamContextMenuAction<void>).first).height, 56);
  });

  testWidgets('the context menu anchor theme backgroundColor fills the selected row', (tester) async {
    await tester.pumpWidget(
      ThemedMenuTestApp(
        platform: .macOS,
        contextMenuAnchorTheme: StreamContextMenuAnchorThemeData(
          actionStyle: StreamContextMenuActionStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected) ? Colors.pink : null,
            ),
          ),
        ),
        child: const TestMenu(),
      ),
    );
    await openMenu(tester);

    final button = tester.widget<TextButton>(
      find.descendant(
        of: find.widgetWithText(StreamContextMenuAction<void>, 'MacBook Pro Microphone'),
        matching: find.byType(TextButton),
      ),
    );
    expect(button.style?.backgroundColor?.resolve(const {}), Colors.pink);
  });

  testWidgets('the selected row keeps the row height', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await openMenu(tester);

    expect(
      tester.getSize(find.widgetWithText(StreamContextMenuAction<void>, 'MacBook Pro Microphone')).height,
      32,
    );
  });

  testWidgets('the theme useSheet overrides the platform', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(
        child: StreamAdaptiveMenuAnchorTheme(
          data: StreamAdaptiveMenuAnchorThemeData(useSheet: false),
          child: TestMenu(),
        ),
      ),
    );
    await openMenu(tester);

    expect(find.byType(StreamContextMenu), findsOneWidget);
  });

  testWidgets('the useSheet prop wins over the theme', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(
        platform: .macOS,
        child: StreamAdaptiveMenuAnchorTheme(
          data: StreamAdaptiveMenuAnchorThemeData(useSheet: false),
          child: TestMenu(useSheet: true),
        ),
      ),
    );
    await openMenu(tester);

    expect(find.byType(StreamSheetHeader), findsOneWidget);
  });

  testWidgets('opens the menu spacing.xs below the anchor by default', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));

    expect(tester.widget<MenuAnchor>(find.byType(MenuAnchor)).alignmentOffset, const Offset(0, 8));
  });

  testWidgets('opens the menu above the anchor for the up direction', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(
        platform: .macOS,
        child: TestMenu(direction: VerticalDirection.up),
      ),
    );

    expect(tester.widget<MenuAnchor>(find.byType(MenuAnchor)).alignmentOffset, const Offset(0, -8));
  });

  testWidgets('the theme menuGap moves the menu', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        platform: .macOS,
        menuTheme: StreamAdaptiveMenuAnchorThemeData(
          style: StreamAdaptiveMenuAnchorStyle(menuGap: 12),
        ),
        child: TestMenu(direction: VerticalDirection.up),
      ),
    );

    expect(tester.widget<MenuAnchor>(find.byType(MenuAnchor)).alignmentOffset, const Offset(0, -12));
  });

  testWidgets('the alignmentOffset prop wins over the theme menuGap', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        platform: .macOS,
        menuTheme: StreamAdaptiveMenuAnchorThemeData(
          style: StreamAdaptiveMenuAnchorStyle(menuGap: 12),
        ),
        child: TestMenu(alignmentOffset: Offset(4, 4)),
      ),
    );

    expect(tester.widget<MenuAnchor>(find.byType(MenuAnchor)).alignmentOffset, const Offset(4, 4));
  });

  testWidgets('a merged local theme keeps the app style', (tester) async {
    await tester.pumpWidget(
      ThemedMenuTestApp(
        menuTheme: const StreamAdaptiveMenuAnchorThemeData(
          style: StreamAdaptiveMenuAnchorStyle(menuGap: 12),
        ),
        child: Builder(
          builder: (context) => StreamAdaptiveMenuAnchorTheme(
            data: StreamAdaptiveMenuAnchorTheme.of(
              context,
            ).merge(const StreamAdaptiveMenuAnchorThemeData(useSheet: false)),
            child: const TestMenu(),
          ),
        ),
      ),
    );

    expect(tester.widget<MenuAnchor>(find.byType(MenuAnchor)).alignmentOffset, const Offset(0, 12));
  });

  testWidgets('is reachable through the context extension', (tester) async {
    late StreamAdaptiveMenuAnchorThemeData theme;
    await tester.pumpWidget(
      MenuTestApp(
        child: StreamAdaptiveMenuAnchorTheme(
          data: const StreamAdaptiveMenuAnchorThemeData(useSheet: false),
          child: Builder(
            builder: (context) {
              theme = context.streamAdaptiveMenuAnchorTheme;
              return const SizedBox();
            },
          ),
        ),
      ),
    );

    expect(theme.useSheet, isFalse);
  });

  test('lerps between two themes', () {
    const a = StreamAdaptiveMenuAnchorThemeData(style: StreamAdaptiveMenuAnchorStyle(menuGap: 0));
    const b = StreamAdaptiveMenuAnchorThemeData(style: StreamAdaptiveMenuAnchorStyle(menuGap: 10));

    expect(StreamAdaptiveMenuAnchorThemeData.lerp(a, b, 0.5)?.style?.menuGap, 5);
  });
}
