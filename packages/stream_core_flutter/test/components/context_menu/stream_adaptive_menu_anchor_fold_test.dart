import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

import 'adaptive_menu_anchor_harness.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('a collapsible section starts folded on ${platform.name}', (
      tester,
    ) async {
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

      // The heading is what is left to press; its rows are away.
      expect(find.text('Input device'), findsOneWidget);
      expect(find.text('Jabra Evolve2 65'), findsNothing);

      await tester.tap(find.text('Input device'));
      await tester.pumpAndSettle();

      expect(find.text('Jabra Evolve2 65'), findsOneWidget);

      await tester.tap(find.text('Input device'));
      await tester.pumpAndSettle();

      expect(find.text('Jabra Evolve2 65'), findsNothing);
    });

    testWidgets('an expanded section stays open across a rebuild on '
        '${platform.name}', (tester) async {
      // The sections are rebuilt whenever the anchor's parent rebuilds, which
      // a menu over live call state does constantly. The fold is keyed by
      // heading precisely so it survives that.
      Widget menu(String label) => MenuTestApp(
        platform: platform,
        child: TestMenu(
          sections: [
            StreamMenuSection(
              heading: 'Input device',
              collapsible: true,
              entries: [StreamMenuEntry(label: label)],
            ),
          ],
        ),
      );

      await tester.pumpWidget(menu('Jabra Evolve2 65'));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Input device'));
      await tester.pumpAndSettle();
      expect(find.text('Jabra Evolve2 65'), findsOneWidget);

      await tester.pumpWidget(menu('MacBook Pro Microphone'));
      await tester.pumpAndSettle();

      expect(find.text('MacBook Pro Microphone'), findsOneWidget);
    });
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('an untouched section keeps its default on ${platform.name}', (
      tester,
    ) async {
      Widget build(int tick) => MenuTestApp(
        platform: platform,
        child: TestMenu(
          sections: [
            // Two defaults at once: whichever order they are built in, each
            // has to come out the way it asked for.
            StreamMenuSection(
              heading: 'Input device',
              collapsible: true,
              entries: [StreamMenuEntry(label: 'Jabra $tick')],
            ),
            StreamMenuSection(
              heading: 'Quality',
              collapsible: true,
              initiallyCollapsed: false,
              entries: [StreamMenuEntry(label: 'Auto $tick')],
            ),
          ],
        ),
      );

      await tester.pumpWidget(build(0));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // The menu rebuilds constantly off call state while it is open.
      for (var tick = 1; tick <= 3; tick++) {
        await tester.pumpWidget(build(tick));
        await tester.pumpAndSettle();

        expect(find.text('Jabra $tick'), findsNothing);
        expect(find.text('Auto $tick'), findsOneWidget);
      }
    });

    testWidgets('an untouched section follows a changed default on '
        '${platform.name}', (tester) async {
      Widget build({required bool initiallyCollapsed}) => MenuTestApp(
        platform: platform,
        child: TestMenu(
          sections: [
            StreamMenuSection(
              heading: 'Quality',
              collapsible: true,
              initiallyCollapsed: initiallyCollapsed,
              entries: const [StreamMenuEntry(label: 'Auto')],
            ),
          ],
        ),
      );

      await tester.pumpWidget(build(initiallyCollapsed: true));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Auto'), findsNothing);

      // Nobody has touched this section, so the default still speaks for it.
      await tester.pumpWidget(build(initiallyCollapsed: false));
      await tester.pumpAndSettle();

      expect(find.text('Auto'), findsOneWidget);
    });

    testWidgets('a fold outlives the section it was made on '
        '${platform.name}', (tester) async {
      Widget build(int tick) => MenuTestApp(
        platform: platform,
        child: TestMenu(
          sections: [
            StreamMenuSection(
              heading: 'Quality',
              collapsible: true,
              initiallyCollapsed: false,
              entries: [StreamMenuEntry(label: 'Auto $tick')],
            ),
          ],
        ),
      );

      await tester.pumpWidget(build(0));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Auto 0'), findsOneWidget);

      await tester.tap(find.text('Quality'));
      await tester.pumpAndSettle();

      // Folded by hand, so it stays folded even though every rebuild hands
      // over a brand new section that says it opens expanded.
      for (var tick = 1; tick <= 3; tick++) {
        await tester.pumpWidget(build(tick));
        await tester.pumpAndSettle();
        expect(find.text('Auto $tick'), findsNothing);
      }
    });
  }
}
