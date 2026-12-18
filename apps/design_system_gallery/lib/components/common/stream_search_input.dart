import 'package:flutter/material.dart';
import 'package:stream_core_flutter/core.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

// =============================================================================
// Playground
// =============================================================================

@widgetbook.UseCase(
  name: 'Playground',
  type: StreamSearchInput,
  path: '[Components]/Common',
)
Widget buildStreamSearchInputPlayground(BuildContext context) {
  final hintText = context.knobs.string(
    label: 'Hint Text',
    initialValue: 'Search',
    description: 'The text shown while the input is empty.',
  );

  final enabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
    description: 'Whether the input accepts text.',
  );

  final readOnly = context.knobs.boolean(
    label: 'Read Only',
    description: 'Whether the text can be selected but not changed.',
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: StreamSearchInput(
        hintText: hintText,
        enabled: enabled,
        readOnly: readOnly,
      ),
    ),
  );
}
