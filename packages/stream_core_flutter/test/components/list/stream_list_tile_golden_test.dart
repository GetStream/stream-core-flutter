import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  group('StreamListTile Golden Tests', () {
    for (final brightness in Brightness.values) {
      goldenTest(
        'renders the slot and state matrix (${brightness.name})',
        fileName: 'stream_list_tile_${brightness.name}',
        builder: () => GoldenTestGroup(
          columns: 1,
          scenarioConstraints: const BoxConstraints.tightFor(width: 360),
          children: [
            GoldenTestScenario(
              name: 'title',
              child: _buildInTheme(
                StreamListTile(title: const Text('Title'), onTap: () {}),
                brightness: brightness,
              ),
            ),
            GoldenTestScenario(
              name: 'all slots',
              child: _buildInTheme(_tile(), brightness: brightness),
            ),
            GoldenTestScenario(
              name: 'selected',
              child: _buildInTheme(_tile(selected: true), brightness: brightness),
            ),
            GoldenTestScenario(
              name: 'disabled',
              child: _buildInTheme(_tile(enabled: false), brightness: brightness),
            ),
          ],
        ),
      );
    }
  });
}

Widget _tile({bool selected = false, bool enabled = true}) {
  return Builder(
    builder: (context) => StreamListTile(
      leading: Icon(context.streamIcons.user),
      title: const Text('Title'),
      subtitle: const Text('Subtitle'),
      description: const Text('Description'),
      trailing: Icon(context.streamIcons.chevronRight),
      selected: selected,
      enabled: enabled,
      onTap: () {},
    ),
  );
}

Widget _buildInTheme(Widget child, {required Brightness brightness}) {
  return Theme(
    data: ThemeData(
      brightness: brightness,
      extensions: [StreamTheme(brightness: brightness)],
    ),
    child: Builder(
      builder: (context) => Material(
        color: StreamTheme.of(context).colorScheme.backgroundApp,
        child: Padding(padding: const EdgeInsets.all(8), child: child),
      ),
    ),
  );
}
