import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  group('StreamBadgeCount Golden Tests', () {
    goldenTest(
      'renders with and without a border in each size and theme',
      fileName: 'stream_badge_count_matrix',
      builder: () => GoldenTestGroup(
        scenarioConstraints: const BoxConstraints(maxWidth: 100),
        children: [
          for (final brightness in Brightness.values)
            for (final borderColor in [null, Colors.red])
              for (final size in StreamBadgeCountSize.values)
                GoldenTestScenario(
                  name: '${brightness.name}_${borderColor == null ? 'plain' : 'border'}_${size.name}',
                  child: _buildInTheme(
                    StreamBadgeCountTheme(
                      data: StreamBadgeCountThemeData(borderColor: borderColor),
                      child: StreamBadgeCount(label: '5', size: size),
                    ),
                    brightness: brightness,
                  ),
                ),
        ],
      ),
    );
  });
}

Widget _buildInTheme(
  Widget child, {
  required Brightness brightness,
}) {
  final streamTheme = StreamTheme(brightness: brightness);
  return Theme(
    data: ThemeData(
      brightness: brightness,
      extensions: [streamTheme],
    ),
    child: Builder(
      builder: (context) => Material(
        color: StreamTheme.of(context).colorScheme.backgroundApp,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Center(child: child),
        ),
      ),
    ),
  );
}
