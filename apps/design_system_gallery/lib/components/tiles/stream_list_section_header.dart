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
  final colorScheme = context.streamColorScheme;
  final spacing = context.streamSpacing;

  final title = context.knobs.string(
    label: 'Title',
    initialValue: 'People',
    description: 'The name of the group below the header.',
  );

  final action = context.knobs.object.dropdown<_HeaderAction>(
    label: 'Action',
    options: _HeaderAction.values,
    initialOption: _HeaderAction.link,
    labelBuilder: (option) => option.label,
    description: 'What sits at the end: nothing, a link, or a link with nothing to open.',
  );

  final actionLabel = context.knobs.string(
    label: 'Action Label',
    initialValue: 'See all',
    description: 'The label of the link at the end.',
  );

  final background = context.knobs.object.dropdown<_HeaderBackground>(
    label: 'Background',
    options: _HeaderBackground.values,
    initialOption: _HeaderBackground.standard,
    labelBuilder: (option) => option.label,
    description: 'Overrides backgroundColor through StreamListSectionHeaderTheme.',
  );

  final padding = context.knobs.double.slider(
    label: 'Horizontal Padding',
    initialValue: spacing.md,
    max: 32,
    divisions: 16,
    description: 'Overrides the horizontal padding through the theme.',
  );

  return Align(
    alignment: Alignment.topCenter,
    child: StreamListSectionHeaderTheme(
      data: StreamListSectionHeaderThemeData(
        backgroundColor: background.resolve(colorScheme),
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: spacing.xs),
      ),
      child: StreamListSectionHeader(
        title: Text(title),
        action: switch (action) {
          _HeaderAction.none => null,
          _HeaderAction.link => StreamInlineLink(
            label: Text(actionLabel),
            onPressed: () => _showTapped(context, actionLabel),
          ),
          _HeaderAction.disabledLink => StreamInlineLink(label: Text(actionLabel)),
        },
      ),
    ),
  );
}

enum _HeaderAction {
  none('None'),
  link('Link'),
  disabledLink('Disabled link');

  const _HeaderAction(this.label);

  final String label;
}

enum _HeaderBackground {
  standard('Default'),
  none('None'),
  elevated('Elevated');

  const _HeaderBackground(this.label);

  final String label;

  Color? resolve(StreamColorScheme colorScheme) => switch (this) {
    standard => null,
    none => StreamColors.transparent,
    elevated => colorScheme.backgroundElevation1,
  };
}

// =============================================================================
// Showcase
// =============================================================================

@widgetbook.UseCase(
  name: 'Showcase',
  type: StreamListSectionHeader,
  path: '[Components]/Tiles',
)
Widget buildStreamListSectionHeaderShowcase(BuildContext context) {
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
            label: 'TITLE ONLY',
            caption: 'A section that shows all of its items',
            child: StreamListSectionHeader(title: const Text('Channels')),
          ),
          _Section(
            label: 'WITH ACTION',
            caption: 'A link at the end opens the rest of the section',
            child: StreamListSectionHeader(
              title: const Text('Messages'),
              action: StreamInlineLink(label: const Text('See all'), onPressed: () => _showTapped(context, 'See all')),
            ),
          ),
          _Section(
            label: 'LONG TITLE',
            caption: 'The title takes the remaining width and the action keeps its size',
            child: StreamListSectionHeader(
              title: const Text(
                'Messages from people you have not talked to before in this workspace',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              action: StreamInlineLink(label: const Text('See all'), onPressed: () => _showTapped(context, 'See all')),
            ),
          ),
          const _Section(
            label: 'IN A LIST',
            caption: 'Headers split search results into groups',
            child: _GroupedList(),
          ),
          _Section(
            label: 'CUSTOM THEME',
            caption: 'StreamListSectionHeaderTheme drops the background for headers on a plain list',
            child: StreamListSectionHeaderTheme(
              data: const StreamListSectionHeaderThemeData(backgroundColor: StreamColors.transparent),
              child: StreamListSectionHeader(
                title: const Text('Channels'),
                action: StreamInlineLink(
                  label: const Text('See all'),
                  onPressed: () => _showTapped(context, 'See all'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _GroupedList extends StatelessWidget {
  const _GroupedList();

  static const _groups = [
    ('People', [('AB', 'Ava Bennett', '@ava_b'), ('BG', 'Ben Golden', '@ben')]),
    ('Channels', [('DR', 'Design reviews', '12 members'), ('RP', 'Release planning', '8 members')]),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (title, items) in _groups) ...[
          StreamListSectionHeader(
            title: Text(title),
            action: StreamInlineLink(label: const Text('See all'), onPressed: () => _showTapped(context, 'See all')),
          ),
          for (final (initials, name, detail) in items)
            Material(
              type: MaterialType.transparency,
              child: StreamListTile(
                leading: StreamAvatar(placeholder: (_) => Text(initials)),
                title: Text(name),
                subtitle: Text(detail),
                onTap: () {},
              ),
            ),
        ],
      ],
    );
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
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(spacing.md, spacing.md, spacing.md, 0),
                child: Text(caption, style: textTheme.captionDefault.copyWith(color: colorScheme.textSecondary)),
              ),
              SizedBox(height: spacing.sm),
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

// Shows which link was tapped, so taps are visible in the gallery.
void _showTapped(BuildContext context, String label) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('Tapped "$label"'),
        duration: const Duration(seconds: 1),
      ),
    );
}
