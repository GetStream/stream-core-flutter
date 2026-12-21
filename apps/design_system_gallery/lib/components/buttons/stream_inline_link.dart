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

// =============================================================================
// Showcase
// =============================================================================

@widgetbook.UseCase(
  name: 'Showcase',
  type: StreamInlineLink,
  path: '[Components]/Buttons',
)
Widget buildStreamInlineLinkShowcase(BuildContext context) {
  final colorScheme = context.streamColorScheme;
  final textTheme = context.streamTextTheme;
  final spacing = context.streamSpacing;

  return DefaultTextStyle(
    style: textTheme.bodyDefault.copyWith(color: colorScheme.textPrimary),
    child: SingleChildScrollView(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing.xl,
        children: [
          _Section(
            label: 'ENABLED',
            caption: 'Accent text that responds to taps',
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
            ),
          ),
          _Section(
            label: 'DISABLED',
            caption: 'Greyed out, and ignores taps',
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StreamInlineLink(label: const Text('See all')),
            ),
          ),
          _Section(
            label: 'IN A SECTION HEADER',
            caption: 'Opens the rest of a section that shows only its first items',
            child: StreamListSectionHeader(
              title: const Text('Messages'),
              action: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
            ),
          ),
        ],
      ),
    ),
  );
}

// =============================================================================
// Shared Widgets
// =============================================================================

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.caption, required this.child});

  final String label;
  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;
    final textTheme = context.streamTextTheme;
    final boxShadow = context.streamBoxShadow;
    final radius = context.streamRadius;
    final spacing = context.streamSpacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(label: label),
        SizedBox(height: spacing.md),
        Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.all(spacing.md),
          decoration: BoxDecoration(
            color: colorScheme.backgroundElevation1,
            borderRadius: BorderRadius.all(radius.lg),
            boxShadow: boxShadow.elevation1,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.all(radius.lg),
            border: Border.all(color: colorScheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.sm,
            children: [
              Text(caption, style: textTheme.captionDefault.copyWith(color: colorScheme.textSecondary)),
              child,
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;
    final textTheme = context.streamTextTheme;
    final radius = context.streamRadius;
    final spacing = context.streamSpacing;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: spacing.xs),
      decoration: BoxDecoration(
        color: colorScheme.accentPrimary,
        borderRadius: BorderRadius.all(radius.xs),
      ),
      child: Text(
        label,
        style: textTheme.metadataEmphasis.copyWith(
          color: colorScheme.textOnAccent,
          letterSpacing: 1,
          fontSize: 9,
        ),
      ),
    );
  }
}
