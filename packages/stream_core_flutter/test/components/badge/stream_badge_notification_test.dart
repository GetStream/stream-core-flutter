import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamBadgeNotification lets a tap on the badge reach its child', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _wrap(
        StreamBadgeNotification(
          label: '5',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps += 1,
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
    );

    await tester.tapAt(tester.getCenter(find.text('5')));

    expect(taps, 1);
  });

  testWidgets('StreamBadgeNotification with an empty label shows no count', (tester) async {
    await tester.pumpWidget(_wrap(StreamBadgeNotification(label: '')));

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('StreamBadgeNotification.dot is announced by its semanticLabel', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(_wrap(StreamBadgeNotification.dot(semanticLabel: 'Unread')));

    expect(find.bySemanticsLabel('Unread'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('StreamBadgeNotification.dot without a semanticLabel announces nothing', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(_wrap(StreamBadgeNotification.dot()));

    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    handle.dispose();
  });

  testWidgets('StreamBadgeNotification.dot lets a tap on the dot reach its child', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      _wrap(
        StreamBadgeNotification.dot(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps += 1,
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
    );

    final dot = find.descendant(
      of: find.byType(StreamBadgeNotification),
      matching: find.byType(AnimatedContainer),
    );
    await tester.tapAt(tester.getCenter(dot));

    expect(taps, 1);
  });
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: Scaffold(body: Center(child: child)),
  );
}
