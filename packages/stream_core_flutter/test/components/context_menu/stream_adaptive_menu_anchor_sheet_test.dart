import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

import 'adaptive_menu_anchor_harness.dart';

void main() {
  testWidgets('shows the title in the sheet header', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));
    await openMenu(tester);

    expect(find.descendant(of: find.byType(StreamSheetHeader), matching: find.text('Microphone')), findsOneWidget);
  });

  testWidgets('makes the sheet rows 48 tall', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));
    await openMenu(tester);

    expect(tester.getSize(find.byType(StreamListTile).first).height, 48);
  });

  testWidgets('keeps the sheet rows at 48 under an app list tile theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        listTileTheme: StreamListTileThemeData(
          contentPadding: EdgeInsets.all(24),
        ),
        child: TestMenu(),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final row = tester.getSize(find.byType(StreamListTile).first);
    expect(row.height, 48);
  });

  testWidgets('sheetTileStyle reaches the sheet rows', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        menuTheme: StreamAdaptiveMenuAnchorThemeData(
          style: StreamAdaptiveMenuAnchorStyle(
            sheetTileStyle: StreamListTileThemeData(
              contentPadding: EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        child: TestMenu(),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final row = tester.getSize(find.byType(StreamListTile).first);
    expect(row.height, 56);
  });

  // The sheet is a route of its own; a theme wrapped around the anchor
  // still reaches it.
  testWidgets('a local theme around the anchor reaches its sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MenuTestApp(
        child: StreamAdaptiveMenuAnchorTheme(
          data: StreamAdaptiveMenuAnchorThemeData(
            style: StreamAdaptiveMenuAnchorStyle(
              sheetTileStyle: StreamListTileThemeData(
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          child: TestMenu(),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final row = tester.getSize(find.byType(StreamListTile).first);
    expect(row.height, 56);
  });

  // A selected row's fill is rounded, and running it flush into the sheet's
  // edges looks like a rendering mistake.
  testWidgets('insets sheet rows so a selected fill clears the edges', (
    tester,
  ) async {
    await tester.pumpWidget(
      // ignore: avoid_redundant_argument_values
      const MenuTestApp(platform: .android, child: TestMenu()),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final sheet = tester.getRect(find.byType(StreamSheetHeader).first);
    final row = tester.getRect(find.byType(StreamListTile).first);

    expect(row.left - sheet.left, 4);
    expect(sheet.right - row.right, 4);
  });

  testWidgets('the theme sheetPadding insets the sheet rows', (tester) async {
    await tester.pumpWidget(
      const ThemedMenuTestApp(
        menuTheme: StreamAdaptiveMenuAnchorThemeData(
          style: StreamAdaptiveMenuAnchorStyle(sheetPadding: EdgeInsets.symmetric(horizontal: 16)),
        ),
        child: TestMenu(),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final sheet = tester.getRect(find.byType(StreamSheetHeader).first);
    final row = tester.getRect(find.byType(StreamListTile).first);
    expect(row.left - sheet.left, 16);
    expect(sheet.right - row.right, 16);
  });
}
