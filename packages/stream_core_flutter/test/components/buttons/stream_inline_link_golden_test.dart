import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  group('StreamInlineLink Golden Tests', () {
    for (final brightness in Brightness.values) {
      goldenTest(
        'renders enabled and disabled in ${brightness.name} theme',
        fileName: 'stream_inline_link_${brightness.name}_matrix',
        builder: () => GoldenTestGroup(
          children: [
            GoldenTestScenario(
              name: 'enabled',
              child: _buildInTheme(
                (context) => StreamInlineLink(label: const Text('See all'), onPressed: () {}),
                brightness: brightness,
              ),
            ),
            GoldenTestScenario(
              name: 'disabled',
              child: _buildInTheme(
                (context) => StreamInlineLink(label: const Text('See all')),
                brightness: brightness,
              ),
            ),
          ],
        ),
      );
    }
  });
}

Widget _buildInTheme(WidgetBuilder builder, {Brightness brightness = Brightness.light}) {
  final streamTheme = StreamTheme(brightness: brightness);
  return Theme(
    data: ThemeData(brightness: brightness, extensions: [streamTheme]),
    child: Builder(
      builder: (context) => Material(
        color: StreamTheme.of(context).colorScheme.backgroundApp,
        child: Padding(padding: const EdgeInsets.all(8), child: builder(context)),
      ),
    ),
  );
}
