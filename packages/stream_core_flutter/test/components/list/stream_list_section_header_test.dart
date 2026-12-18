import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamListSectionHeader draws the title', (tester) async {
    await tester.pumpWidget(_wrap(StreamListSectionHeader(title: const Text('People'))));

    expect(find.text('People'), findsOneWidget);
  });

  testWidgets('StreamListSectionHeader draws the action after the title', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamListSectionHeader(
          title: const Text('People'),
          action: const Text('See all'),
        ),
      ),
    );

    final titleRight = tester.getTopRight(find.text('People')).dx;
    expect(tester.getTopLeft(find.text('See all')).dx, greaterThan(titleRight));
  });

  testWidgets('StreamListSectionHeader marks the title as a heading', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(_wrap(StreamListSectionHeader(title: const Text('People'))));

    expect(tester.semantics.find(find.text('People')), isSemantics(label: 'People', isHeader: true));
    handle.dispose();
  });

  testWidgets('StreamListSectionHeader uses the background color of its theme', (tester) async {
    const color = Color(0xFF123456);
    await tester.pumpWidget(
      _wrap(
        StreamListSectionHeaderTheme(
          data: const StreamListSectionHeaderThemeData(backgroundColor: color),
          child: StreamListSectionHeader(title: const Text('People')),
        ),
      ),
    );

    final box = tester.widget<ColoredBox>(
      find.descendant(of: find.byType(StreamListSectionHeader), matching: find.byType(ColoredBox)),
    );
    expect(box.color, color);
  });

  testWidgets('StreamListSectionHeader is drawn by the component factory when it has a builder', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamComponentFactory(
          builders: StreamComponentBuilders(
            listSectionHeader: (context, props) => const Text('Custom header'),
          ),
          child: StreamListSectionHeader(title: const Text('People')),
        ),
      ),
    );

    expect(find.text('Custom header'), findsOneWidget);
  });

  testWidgets('StreamListSectionHeader puts the action before the title in RTL', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Directionality(
          textDirection: TextDirection.rtl,
          child: StreamListSectionHeader(title: const Text('People'), action: const Text('See all')),
        ),
      ),
    );

    final titleLeft = tester.getTopLeft(find.text('People')).dx;
    expect(tester.getTopRight(find.text('See all')).dx, lessThan(titleLeft));
  });

  testWidgets('StreamListSectionHeader keeps an inline link action a separate link for screen readers', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(
      _wrap(
        StreamListSectionHeader(
          title: const Text('People'),
          action: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
        ),
      ),
    );

    expect(
      tester.semantics.find(find.text('See all')),
      isSemantics(label: 'See all', isLink: true, isHeader: false, hasTapAction: true),
    );
    handle.dispose();
  });
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: Scaffold(
      body: Align(alignment: Alignment.topCenter, child: child),
    ),
  );
}
