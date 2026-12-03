import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

import 'adaptive_menu_anchor_harness.dart';

void main() {
  testWidgets('a heading matches the anchored rows', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final heading = tester.getRect(find.byType(StreamContextMenuHeading).first);
    final row = tester.getRect(find.byType(StreamContextMenuAction<void>).first);
    expect(heading.height, 32);
    expect(heading.width, row.width);
    // The heading's label starts where the row's content does.
    expect(
      tester.getTopLeft(find.text('Microphone')).dx,
      tester.getTopLeft(find.byType(StreamRadioIndicator).first).dx,
    );
  });

  testWidgets('a heading follows a taller anchored row', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(
        platform: .macOS,
        child: TestMenu(
          menuItemStyle: StreamContextMenuActionStyle(
            minimumSize: WidgetStatePropertyAll(Size(200, 48)),
            padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(StreamContextMenuHeading).first).height, 48);
    expect(
      tester.getTopLeft(find.text('Microphone')).dx,
      tester.getTopLeft(find.byType(StreamRadioIndicator).first).dx,
    );
  });

  testWidgets('the context menu anchor theme headingStyle reaches the anchored headings', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        platform: .macOS,
        contextMenuAnchorTheme: StreamContextMenuAnchorThemeData(
          headingStyle: StreamContextMenuHeadingStyle(minimumSize: WidgetStatePropertyAll(Size(200, 24))),
        ),
        child: TestMenu(),
      ),
    );
    await openMenu(tester);

    expect(tester.getSize(find.byType(StreamContextMenuHeading).first).height, 24);
  });

  testWidgets('a heading lines up with the sheet rows', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Speaker')).dx,
      tester.getTopLeft(find.byType(StreamRadioIndicator).last).dx,
    );
  });

  testWidgets('the theme sheetHeadingStyle reaches the sheet headings', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        menuTheme: StreamAdaptiveMenuAnchorThemeData(
          style: StreamAdaptiveMenuAnchorStyle(
            sheetHeadingStyle: StreamContextMenuHeadingStyle(minimumSize: WidgetStatePropertyAll(Size(0, 56))),
          ),
        ),
        child: TestMenu(),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(StreamContextMenuHeading).first).height, 56);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('a collapsible heading reports its fold on ${platform.name}', (tester) async {
      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: const TestMenu(
            sections: [
              StreamMenuSection(
                heading: 'Input device',
                collapsible: true,
                entries: [StreamMenuEntry(label: 'Jabra Evolve2 65')],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      StreamContextMenuHeading heading() =>
          tester.widget<StreamContextMenuHeading>(find.byType(StreamContextMenuHeading));

      expect(heading().props.isExpanded, isFalse);

      await tester.tap(find.text('Input device'));
      await tester.pumpAndSettle();

      expect(heading().props.isExpanded, isTrue);
    });
  }

  testWidgets('a plain heading is not a fold', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final heading = tester.widget<StreamContextMenuHeading>(find.byType(StreamContextMenuHeading).first);
    expect(heading.props.isExpanded, isNull);
    expect(heading.props.onTap, isNull);
  });
}
