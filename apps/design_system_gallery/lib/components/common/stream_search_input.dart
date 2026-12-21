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

// =============================================================================
// Showcase
// =============================================================================

@widgetbook.UseCase(
  name: 'Showcase',
  type: StreamSearchInput,
  path: '[Components]/Common',
)
Widget buildStreamSearchInputShowcase(BuildContext context) {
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
            label: 'EMPTY',
            caption: 'A search icon and the hint, with no clear button',
            child: StreamSearchInput(hintText: 'Search'),
          ),
          const _Section(
            label: 'WITH TEXT',
            caption: 'A clear button appears once there is text, and empties the field',
            child: _SearchInputWithText(text: 'Design system'),
          ),
          _Section(
            label: 'READ ONLY',
            caption: 'A search bar that opens a search screen when tapped',
            child: StreamSearchInput(hintText: 'Search messages', readOnly: true, onTap: () {}),
          ),
          _Section(
            label: 'DISABLED',
            caption: 'The input does not take focus or text',
            child: StreamSearchInput(hintText: 'Search', enabled: false),
          ),
        ],
      ),
    ),
  );
}

class _SearchInputWithText extends StatefulWidget {
  const _SearchInputWithText({required this.text});

  final String text;

  @override
  State<_SearchInputWithText> createState() => _SearchInputWithTextState();
}

class _SearchInputWithTextState extends State<_SearchInputWithText> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamSearchInput(controller: _controller, hintText: 'Search');
  }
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
