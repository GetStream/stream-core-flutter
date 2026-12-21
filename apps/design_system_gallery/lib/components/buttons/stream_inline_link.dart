import 'package:flutter/material.dart';
import 'package:stream_core_flutter/chat.dart';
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
  final colorScheme = context.streamColorScheme;
  final textTheme = context.streamTextTheme;

  final label = context.knobs.string(
    label: 'Label',
    initialValue: 'See all',
    description: 'The text of the link.',
  );

  final enabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
    description: 'Whether the link responds to taps, greyed out when not.',
  );

  final linkColor = context.knobs.object.dropdown<_LinkColor>(
    label: 'Foreground Color',
    options: _LinkColor.values,
    initialOption: _LinkColor.standard,
    labelBuilder: (option) => option.label,
    description: 'Overrides foregroundColor in the style, which colors the text and its underline.',
  );

  final linkTextStyle = context.knobs.object.dropdown<_LinkTextStyle>(
    label: 'Text Style',
    options: _LinkTextStyle.values,
    initialOption: _LinkTextStyle.standard,
    labelBuilder: (option) => option.label,
    description: 'Overrides textStyle in the style, underlined while hovered, focused or pressed.',
  );

  final foregroundColor = linkColor.resolve(colorScheme);
  final textStyle = linkTextStyle.resolve(textTheme);

  return Center(
    child: StreamInlineLink(
      label: Text(label),
      style: StreamInlineLinkStyle(
        foregroundColor: foregroundColor == null ? null : _greyedOutWhileDisabled(foregroundColor, colorScheme),
        textStyle: textStyle == null ? null : _underlinedWhileActive(textStyle),
      ),
      onPressed: enabled ? () => _showTapped(context, label) : null,
    ),
  );
}

enum _LinkColor {
  standard('Default'),
  success('Success'),
  error('Error'),
  primary('Primary text');

  const _LinkColor(this.label);

  final String label;

  Color? resolve(StreamColorScheme colorScheme) => switch (this) {
    standard => null,
    success => colorScheme.accentSuccess,
    error => colorScheme.accentError,
    primary => colorScheme.textPrimary,
  };
}

enum _LinkTextStyle {
  standard('Default'),
  body('Body emphasis'),
  metadata('Metadata emphasis');

  const _LinkTextStyle(this.label);

  final String label;

  TextStyle? resolve(StreamTextTheme textTheme) => switch (this) {
    standard => null,
    body => textTheme.bodyEmphasis,
    metadata => textTheme.metadataEmphasis,
  };
}

// Keeps the disabled color, which a style replacing the default color would lose.
WidgetStateProperty<Color?> _greyedOutWhileDisabled(Color color, StreamColorScheme colorScheme) {
  return WidgetStateProperty.fromMap({
    WidgetState.disabled: colorScheme.textDisabled,
    WidgetState.any: color,
  });
}

// Underlines the text while hovered, focused or pressed, as the default style does.
WidgetStateProperty<TextStyle?> _underlinedWhileActive(TextStyle style) {
  return WidgetStateProperty.fromMap({
    WidgetState.hovered | WidgetState.focused | WidgetState.pressed: style.copyWith(
      decoration: TextDecoration.underline,
    ),
    WidgetState.any: style,
  });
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
              child: StreamInlineLink(label: const Text('See all'), onPressed: () => _showTapped(context, 'See all')),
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
              action: StreamInlineLink(label: const Text('See all'), onPressed: () => _showTapped(context, 'See all')),
            ),
          ),
          _Section(
            label: 'CUSTOM COLOR',
            caption: 'A style sets foregroundColor, which colors the text and its underline',
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StreamInlineLink(
                label: const Text('Retry'),
                style: StreamInlineLinkStyle(
                  foregroundColor: _greyedOutWhileDisabled(colorScheme.accentError, colorScheme),
                ),
                onPressed: () => _showTapped(context, 'Retry'),
              ),
            ),
          ),
          _Section(
            label: 'IN A MESSAGE ANNOTATION',
            caption: 'Takes the annotation trailing text style and color, so it reads as part of the line',
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StreamMessageAnnotation(
                leading: Icon(context.streamIcons.arrowUpRight),
                label: const Text('Also sent in channel'),
                separator: StreamMessageAnnotation.separator,
                trailing: StreamInlineLink(label: const Text('View'), onPressed: () => _showTapped(context, 'View')),
                style: StreamMessageAnnotationStyle.from(trailingTextColor: colorScheme.textLink),
              ),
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
