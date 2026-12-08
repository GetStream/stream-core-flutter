import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/video.dart';

import 'adaptive_menu_anchor_harness.dart';

void main() {
  testWidgets('opens a sheet on Android', (tester) async {
    await tester.pumpWidget(
      // ignore: avoid_redundant_argument_values
      const MenuTestApp(platform: .android, child: TestMenu()),
    );

    expect(find.byType(StreamListTile), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(StreamSheetHeader), findsOneWidget);
    expect(find.byType(StreamListTile), findsNWidgets(3));
    expect(find.byType(StreamContextMenuAction<void>), findsNothing);
  });

  testWidgets('opens a sheet on iOS', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(platform: .iOS, child: TestMenu()),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(StreamListTile), findsNWidgets(3));
  });

  testWidgets('opens an anchored menu on macOS', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(platform: .macOS, child: TestMenu()),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(StreamContextMenuAction<void>), findsNWidgets(3));
    expect(find.byType(StreamSheetHeader), findsNothing);
    expect(find.byType(StreamListTile), findsNothing);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    final name = platform.name;

    testWidgets('draws a plain row where there is no choice on $name', (
      tester,
    ) async {
      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: const TestMenu(
            sections: [
              StreamMenuSection(
                entries: [
                  StreamMenuEntry(
                    label: 'Rene',
                    leading: Icon(Icons.person),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Rene'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.byType(StreamRadioIndicator), findsNothing);
      expect(find.byType(StreamContextMenuHeading), findsNothing);
    });
  }

  testWidgets('tapping a row with nothing to press leaves the menu up', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MenuTestApp(
        platform: .macOS,
        child: TestMenu(
          sections: [
            StreamMenuSection(entries: [StreamMenuEntry(label: 'Rene')]),
          ],
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rene'));
    await tester.pumpAndSettle();

    expect(find.text('Rene'), findsOneWidget);
  });

  testWidgets('keeps the design row when no override is given', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MenuTestApp(platform: .macOS, child: TestMenu()),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final row = tester.getSize(
      find.byType(StreamContextMenuAction<void>).first,
    );
    expect(row.height, 32);
  });

  testWidgets('does not let the panel clip the menu shadow', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(platform: .macOS, child: TestMenu()),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MenuAnchor>(find.byType(MenuAnchor)).clipBehavior,
      Clip.none,
    );
  });

  testWidgets('menuElevation reaches the menu', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(
        platform: .macOS,
        child: TestMenu(menuElevation: 0),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<StreamContextMenu>(find.byType(StreamContextMenu)).elevation,
      0,
    );
  });

  testWidgets('useSheet overrides the platform', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(platform: .macOS, child: TestMenu(useSheet: true)),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(StreamListTile), findsNWidgets(3));
  });

  // The anchor has to be given loose constraints for a SizedBox inside it to
  // mean anything: MenuTestApp's Material is sized to the viewport and hands
  // its child tight constraints.
  Future<double> openMenuUnder(
    WidgetTester tester, {
    required double anchorWidth,
    required bool matchAnchorWidth,
  }) async {
    await tester.pumpWidget(
      MenuTestApp(
        platform: TargetPlatform.macOS,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: anchorWidth,
            child: TestMenu(matchAnchorWidth: matchAnchorWidth),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    return tester.getSize(find.byType(StreamContextMenu).first).width;
  }

  testWidgets('sizes the menu to its content by default', (tester) async {
    final width = await openMenuUnder(
      tester,
      anchorWidth: 600,
      matchAnchorWidth: false,
    );

    // Content-sized, and capped by the anchor's own maximum.
    expect(width, lessThan(600));
    expect(
      width,
      lessThanOrEqualTo(StreamContextMenuAnchor.defaultConstraints.maxWidth),
    );
  });

  testWidgets('matchAnchorWidth stretches the menu to the anchor', (
    tester,
  ) async {
    final width = await openMenuUnder(
      tester,
      anchorWidth: 600,
      matchAnchorWidth: true,
    );

    expect(width, 600);
  });

  // A field narrower than the row's own 200px minimum: the tight width has
  // to win, or the panel overflows its field.
  testWidgets('matchAnchorWidth holds below the row minimum width', (
    tester,
  ) async {
    final width = await openMenuUnder(
      tester,
      anchorWidth: 160,
      matchAnchorWidth: true,
    );

    expect(width, 160);
  });

  // The presentation is the anchor's business; what the builder sees must not
  // depend on it, or an anchor's caret would rotate on one platform only.
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    final name = platform.name;

    testWidgets('reports isOpen to the builder on $name', (tester) async {
      await tester.pumpWidget(
        MenuTestApp(platform: platform, child: const TestMenu()),
      );

      expect(find.text('closed'), findsOneWidget);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('showing'), findsOneWidget);
    });

    testWidgets('closes itself before reporting the choice on $name', (
      tester,
    ) async {
      String? picked;

      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: TestMenu(onPicked: (label) => picked = label),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jabra Evolve2 65'));
      await tester.pumpAndSettle();

      expect(picked, 'Jabra Evolve2 65');
      expect(find.text('closed'), findsOneWidget);
    });

    testWidgets('leaves the dialog it is shown in open on $name', (
      tester,
    ) async {
      String? picked;

      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => Center(
                  child: TestMenu(onPicked: (label) => picked = label),
                ),
              ),
              child: const Text('dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('dialog'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Jabra Evolve2 65'));
      await tester.pumpAndSettle();

      expect(picked, 'Jabra Evolve2 65');
      expect(find.text('closed'), findsOneWidget);
    });

    testWidgets('shows every section heading on $name', (tester) async {
      await tester.pumpWidget(
        MenuTestApp(platform: platform, child: const TestMenu()),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Speaker'), findsOneWidget);
      // 'Microphone' is both the sheet title and a section heading, so it is
      // matched loosely.
      expect(find.text('Microphone'), findsWidgets);
    });
  }

  testWidgets('draws no heading over a section with no rows', (tester) async {
    await tester.pumpWidget(
      const MenuTestApp(
        child: TestMenu(
          useSheet: false,
          sections: [
            StreamMenuSection(heading: 'Speaker'),
            StreamMenuSection(
              heading: 'Microphone',
              entries: [StreamMenuEntry(label: 'Jabra Evolve2 65')],
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Speaker'), findsNothing);
    expect(find.text('Microphone'), findsOneWidget);
  });

  test('hasEntries is false when every section is empty', () {
    expect(const [StreamMenuSection()].hasEntries, isFalse);
  });

  test('hasEntries is true when a section has a row', () {
    expect(
      const [
        StreamMenuSection(),
        StreamMenuSection(entries: [StreamMenuEntry(label: 'Headset')]),
      ].hasEntries,
      isTrue,
    );
  });

  test('hasEntries is true when a section has content alone', () {
    final sections = [
      StreamMenuSection(content: (context, controller) => const Text('reactions')),
    ];

    expect(sections.hasEntries, isTrue);
  });

  // The value a row reports, which both presentations draw at the far end of
  // the row: the On beside a toggle, the resolution beside a quality picker.
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets("draws an option's trailing on ${platform.name}", (
      tester,
    ) async {
      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: const TestMenu(
            sections: [
              StreamMenuSection(
                entries: [
                  StreamMenuEntry(
                    label: 'Noise cancellation',
                    trailing: Text('On'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Noise cancellation'), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
    });

    testWidgets("draws a section's content on ${platform.name}", (
      tester,
    ) async {
      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: TestMenu(
            sections: [
              StreamMenuSection(
                heading: 'Reactions',
                content: (context, controller) => const Text('strip'),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('strip'), findsOneWidget);
      // A heading labels content as readily as it labels rows.
      expect(find.text('Reactions'), findsOneWidget);
      // Content is not a row, so it carries none of the row's chrome.
      expect(find.byType(StreamListTile), findsNothing);
      expect(find.byType(StreamContextMenuAction<void>), findsNothing);
    });

    testWidgets('content closes the menu through the controller on '
        '${platform.name}', (tester) async {
      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: TestMenu(
            sections: [
              StreamMenuSection(
                content: (context, controller) => TextButton(
                  onPressed: controller.close,
                  child: const Text('send'),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('showing'), findsOneWidget);

      await tester.tap(find.text('send'));
      await tester.pumpAndSettle();

      expect(find.text('closed'), findsOneWidget);
      expect(find.text('send'), findsNothing);
    });
  }

  // A row reporting state the menu is showing keeps the menu up, so the value
  // it just changed is visible rather than hidden behind the dismissal.
  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('closeOnActivate false leaves the menu up on ${platform.name}', (
      tester,
    ) async {
      var picked = 0;

      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: TestMenu(
            sections: [
              StreamMenuSection(
                entries: [
                  StreamMenuEntry(
                    label: 'Closed captions',
                    closeOnActivate: false,
                    onSelected: () => picked++,
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Closed captions'));
      await tester.pumpAndSettle();

      expect(picked, 1);
      expect(find.text('showing'), findsOneWidget);
      expect(find.text('Closed captions'), findsOneWidget);
    });
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('announces the selected choice as checked in a group on ${platform.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MenuTestApp(platform: platform, child: const TestMenu()));
      await openMenu(tester);

      expect(
        tester.getSemantics(find.text('MacBook Pro Microphone')),
        containsSemantics(hasCheckedState: true, isChecked: true, isInMutuallyExclusiveGroup: true),
      );
      semantics.dispose();
    });

    testWidgets('does not announce the selected choice as selected on ${platform.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MenuTestApp(platform: platform, child: const TestMenu()));
      await openMenu(tester);

      expect(tester.getSemantics(find.text('MacBook Pro Microphone')), isNot(containsSemantics(isSelected: true)));
      semantics.dispose();
    });

    testWidgets('announces an unselected choice as unchecked in a group on ${platform.name}', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MenuTestApp(platform: platform, child: const TestMenu()));
      await openMenu(tester);

      expect(
        tester.getSemantics(find.text('Jabra Evolve2 65')),
        containsSemantics(hasCheckedState: true, isChecked: false, isInMutuallyExclusiveGroup: true),
      );
      semantics.dispose();
    });
  }

  testWidgets('a row with nothing to press is not a button', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MenuTestApp(
        platform: .macOS,
        child: TestMenu(
          sections: [
            StreamMenuSection(entries: [StreamMenuEntry(label: 'Rene')]),
          ],
        ),
      ),
    );
    await openMenu(tester);

    expect(
      tester.getSemantics(find.text('Rene')),
      isNot(containsSemantics(isButton: true)),
    );
    semantics.dispose();
  });

  testWidgets('fills the selected anchored row', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await openMenu(tester);

    final action = tester.widget<StreamContextMenuAction<void>>(
      find.widgetWithText(StreamContextMenuAction<void>, 'MacBook Pro Microphone'),
    );
    expect(action.props.selected, isTrue);
  });

  testWidgets('does not fill an unselected anchored row', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await openMenu(tester);

    final action = tester.widget<StreamContextMenuAction<void>>(
      find.widgetWithText(StreamContextMenuAction<void>, 'Jabra Evolve2 65'),
    );
    expect(action.props.selected, isFalse);
  });

  testWidgets('fills the selected sheet row', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));
    await openMenu(tester);

    final row = find.widgetWithText(StreamListTile, 'MacBook Pro Microphone');
    final ink = tester.widget<Ink>(find.descendant(of: row, matching: find.byType(Ink)));
    final colorScheme = tester.element(row).streamColorScheme;
    expect((ink.decoration! as ShapeDecoration).color, colorScheme.backgroundSelected);
  });

  testWidgets('does not fill an unselected sheet row', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));
    await openMenu(tester);

    final row = find.widgetWithText(StreamListTile, 'Jabra Evolve2 65');
    final ink = tester.widget<Ink>(find.descendant(of: row, matching: find.byType(Ink)));
    expect((ink.decoration! as ShapeDecoration).color, StreamColors.transparent);
  });

  testWidgets('draws the anchored menu radios at the small size', (tester) async {
    await tester.pumpWidget(const MenuTestApp(platform: .macOS, child: TestMenu()));
    await openMenu(tester);

    final radio = tester.widget<StreamRadioIndicator>(
      find.descendant(
        of: find.widgetWithText(StreamContextMenuAction<void>, 'MacBook Pro Microphone'),
        matching: find.byType(StreamRadioIndicator),
      ),
    );
    expect(radio.size, StreamRadioButtonSize.sm);
  });

  testWidgets('draws the sheet radios at the medium size', (tester) async {
    await tester.pumpWidget(const MenuTestApp(child: TestMenu()));
    await openMenu(tester);

    final radio = tester.widget<StreamRadioIndicator>(
      find.descendant(
        of: find.widgetWithText(StreamListTile, 'MacBook Pro Microphone'),
        matching: find.byType(StreamRadioIndicator),
      ),
    );
    expect(radio.size, StreamRadioButtonSize.md);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
    testWidgets('passes child to the builder on ${platform.name}', (tester) async {
      const prebuilt = Text('prebuilt');
      Widget? received;

      await tester.pumpWidget(
        MenuTestApp(
          platform: platform,
          child: StreamAdaptiveMenuAnchor(
            sections: const [],
            child: prebuilt,
            builder: (context, controller, child) {
              received = child;
              return child!;
            },
          ),
        ),
      );

      expect(received, same(prebuilt));
      expect(find.text('prebuilt'), findsOneWidget);
    });
  }

  testWidgets('uses the component factory builder when provided', (tester) async {
    await tester.pumpWidget(
      MenuTestApp(
        child: StreamComponentFactory(
          builders: StreamComponentBuilders(
            adaptiveMenuAnchor: (context, props) => Text('custom ${props.sections.length}'),
          ),
          child: const TestMenu(),
        ),
      ),
    );

    expect(find.text('custom 2'), findsOneWidget);
    expect(find.byType(DefaultStreamAdaptiveMenuAnchor), findsNothing);
  });
}
