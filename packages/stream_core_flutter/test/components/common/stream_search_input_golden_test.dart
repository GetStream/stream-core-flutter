import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  final filled = TextEditingController(text: 'Mateo');
  final filledDisabled = TextEditingController(text: 'Mateo');
  tearDownAll(() {
    filled.dispose();
    filledDisabled.dispose();
  });

  group('StreamSearchInput Golden Tests', () {
    for (final brightness in Brightness.values) {
      goldenTest(
        'renders every content and state in ${brightness.name} theme',
        fileName: 'stream_search_input_${brightness.name}_matrix',
        builder: () => GoldenTestGroup(
          columns: 2,
          scenarioConstraints: const BoxConstraints(maxWidth: 320),
          children: [
            GoldenTestScenario(
              name: 'empty',
              child: _buildInTheme((context) => StreamSearchInput(), brightness: brightness),
            ),
            GoldenTestScenario(
              name: 'filled',
              child: _buildInTheme(
                (context) => StreamSearchInput(controller: filled),
                brightness: brightness,
              ),
            ),
            GoldenTestScenario(
              name: 'empty, disabled',
              child: _buildInTheme((context) => StreamSearchInput(enabled: false), brightness: brightness),
            ),
            GoldenTestScenario(
              name: 'filled, disabled',
              child: _buildInTheme(
                (context) => StreamSearchInput(
                  controller: filledDisabled,
                  enabled: false,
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
        child: Padding(padding: const EdgeInsets.all(8), child: builder(context)),
      ),
    ),
  );
}
