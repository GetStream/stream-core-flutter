import 'package:flutter/material.dart';
import 'package:stream_core_flutter/core.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

// =============================================================================
// Playground
// =============================================================================

@widgetbook.UseCase(
  name: 'Playground',
  type: StreamInlineLink,
  path: '[Components]/Buttons',
)
Widget buildStreamInlineLinkPlayground(BuildContext context) {
  final label = context.knobs.string(
    label: 'Label',
    initialValue: 'See all',
    description: 'The text of the link.',
  );

  final enabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
    description: 'Whether the link responds to taps.',
  );

  return Center(
    child: StreamInlineLink(
      label: Text(label),
      onPressed: enabled ? () {} : null,
    ),
  );
}
