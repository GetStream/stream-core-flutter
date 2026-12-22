import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  group('StreamListSectionHeader Golden Tests', () {
    for (final brightness in Brightness.values) {
      goldenTest(
        'renders with and without an action in ${brightness.name} theme',
        fileName: 'stream_list_section_header_${brightness.name}_matrix',
        builder: () => GoldenTestGroup(
          columns: 1,
          scenarioConstraints: const BoxConstraints(maxWidth: 400),
          children: [
            GoldenTestScenario(
              name: 'title only',
              child: _buildInTheme(
                (context) => StreamListSectionHeader(title: const Text('Channels')),
                brightness: brightness,
              ),
            ),
            GoldenTestScenario(
              name: 'with action',
              child: _buildInTheme(
                (context) => StreamListSectionHeader(
                  title: const Text('People'),
                  action: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
                ),
                brightness: brightness,
              ),
            ),
            GoldenTestScenario(
              name: 'long title',
              child: _buildInTheme(
                (context) => StreamListSectionHeader(
                  title: const Text('Messages from every channel you are a member of, newest first'),
                  action: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
                ),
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
        child: builder(context),
      ),
    ),
  );
}
