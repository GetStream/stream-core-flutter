import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamBadgeCount takes its elevation from StreamTheme.elevation', (tester) async {
    await _pumpWithTheme(
      tester,
      StreamTheme(elevation: const StreamElevation(level2: 20)),
      StreamBadgeCount(label: '5'),
    );

    expect(_surfaceOf(tester).elevation, 20);
  });

  testWidgets('StreamBadgeCount prefers the elevation of its theme', (tester) async {
    await _pumpWithTheme(
      tester,
      StreamTheme(badgeCountTheme: const StreamBadgeCountThemeData(elevation: 11)),
      StreamBadgeCount(label: '5'),
    );

    expect(_surfaceOf(tester).elevation, 11);
  });

  testWidgets('the badge of a StreamAvatarGroup uses a surrounding StreamBadgeCountTheme', (tester) async {
    await _pumpWithTheme(
      tester,
      StreamTheme(),
      StreamBadgeCountTheme(
        data: const StreamBadgeCountThemeData(backgroundColor: Colors.red, elevation: 11),
        child: StreamAvatarGroup(
          children: [
            for (final name in ['A', 'B', 'C', 'D', 'E']) StreamAvatar(placeholder: (_) => Text(name)),
          ],
        ),
      ),
    );

    expect(_surfaceOf(tester).elevation, 11);
    expect(_surfaceOf(tester).color, Colors.red);
  });
}

Future<void> _pumpWithTheme(WidgetTester tester, StreamTheme theme, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: [theme]),
      home: Center(child: child),
    ),
  );
}

PhysicalShape _surfaceOf(WidgetTester tester) => tester.widget(
  find.descendant(of: find.byType(StreamBadgeCount), matching: find.byType(PhysicalShape)),
);
