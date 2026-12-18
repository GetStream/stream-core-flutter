import 'package:flutter/material.dart';
import 'package:stream_core_flutter/core.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

// =============================================================================
// Playground
// =============================================================================

@widgetbook.UseCase(
  name: 'Playground',
  type: StreamListSectionHeader,
  path: '[Components]/Tiles',
)
Widget buildStreamListSectionHeaderPlayground(BuildContext context) {
  final title = context.knobs.string(
    label: 'Title',
    initialValue: 'People',
    description: 'The name of the group below the header.',
  );

  final showAction = context.knobs.boolean(
    label: 'Show Action',
    initialValue: true,
    description: 'Whether to show a link at the end, for a section that shows only its first items.',
  );

  final actionLabel = context.knobs.string(
    label: 'Action Label',
    initialValue: 'See all',
    description: 'The label of the link at the end.',
  );

  return Align(
    alignment: Alignment.topCenter,
    child: StreamListSectionHeader(
      title: Text(title),
      action: showAction ? StreamInlineLink(label: Text(actionLabel), onPressed: () {}) : null,
    ),
  );
}
