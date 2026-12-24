import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

const _kBarWidth = 390.0;

void main() {
  group('StreamSheetHeader Golden Tests', () {
    goldenTest(
      'renders large and long text',
      fileName: 'stream_sheet_header_text',
      builder: () => GoldenTestGroup(
        scenarioConstraints: const BoxConstraints(maxWidth: _kBarWidth),
        children: [
          GoldenTestScenario.withTextScaleFactor(
            name: 'large text',
            textScaler: const TextScaler.linear(2),
            child: _buildHeaderInTheme(
              StreamSheetHeader(
                automaticallyImplyLeading: false,
                title: const Text('Group chat'),
                subtitle: const Text('12 members'),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'long text',
            child: _buildHeaderInTheme(
              StreamSheetHeader(
                automaticallyImplyLeading: false,
                title: const Text('Weekend trip to the mountains with everyone from work'),
                subtitle: const Text('Mateo, Hannah, Ethan, Olivia, Noah, Sofia, Liam and 12 others'),
              ),
            ),
          ),
          GoldenTestScenario.withTextScaleFactor(
            name: 'large and long text',
            textScaler: const TextScaler.linear(2),
            child: _buildHeaderInTheme(
              StreamSheetHeader(
                automaticallyImplyLeading: false,
                title: const Text('Weekend trip to the mountains with everyone from work'),
                subtitle: const Text('Mateo, Hannah, Ethan, Olivia, Noah, Sofia, Liam and 12 others'),
              ),
            ),
          ),
        ],
      ),
    );
  });
}

Widget _buildHeaderInTheme(Widget header) {
  return Theme(
    data: ThemeData(extensions: [StreamTheme()]),
    child: Builder(
      builder: (context) => Material(
        color: StreamTheme.of(context).colorScheme.backgroundElevation1,
        child: SizedBox(width: _kBarWidth, child: header),
      ),
    ),
  );
}
