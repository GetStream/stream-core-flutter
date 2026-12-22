// ignore_for_file: experimental_member_use

import 'package:flutter/material.dart';
import 'package:stream_core_flutter/video.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _languages = ['English', 'Dutch', 'German', 'Spanish', 'Japanese'];

// The select's visual variants, as the gallery offers them. The component has
// no such enum: each variant is a StreamSelectInputStyle, so a new one is a new
// entry here.
enum _SelectInputStyle {
  outline(null),
  ghost(StreamSelectInputStyle.ghost());

  const _SelectInputStyle(this.style);

  final StreamSelectInputStyle? style;
}

// =============================================================================
// Playground
// =============================================================================

@widgetbook.UseCase(
  name: 'Playground',
  type: StreamSelectInput,
  path: '[Components]/Common',
)
Widget buildStreamSelectInputPlayground(BuildContext context) {
  final icons = context.streamIcons;
  final spacing = context.streamSpacing;

  final style = context.knobs.object.dropdown<_SelectInputStyle>(
    label: 'Style',
    options: _SelectInputStyle.values,
    initialOption: _SelectInputStyle.outline,
    labelBuilder: (option) => option.name,
    description: 'Outline is bordered; ghost (StreamSelectInputStyle.ghost) has no border, only the rings.',
  );

  final labelText = context.knobs.stringOrNull(
    label: 'Label Text',
    initialValue: 'Language',
    description: 'Persistent label rendered above the field.',
  );

  final valueText = context.knobs.stringOrNull(
    label: 'Value Text',
    initialValue: 'English',
    description: 'The starting selection. Clear it to show the hint; tap the field to pick another.',
  );

  final options = context.knobs
      .string(
        label: 'Options',
        initialValue: _languages.join(', '),
        description: 'The menu options, separated by commas. Empty disables the field, as there is nothing to pick.',
      )
      .split(',')
      .map((option) => option.trim())
      .where((option) => option.isNotEmpty)
      .toList();

  final hintText = context.knobs.string(
    label: 'Hint Text',
    initialValue: 'Choose a language',
    description: 'Shown while nothing is selected.',
  );

  final showLeading = context.knobs.boolean(
    label: 'Show Leading Icon',
    description: 'Whether to show an icon before the value.',
  );

  final helperText = context.knobs.stringOrNull(
    label: 'Helper Text',
    description: 'Message displayed below the field.',
  );

  final helperState = context.knobs.object.dropdown<StreamHelperState>(
    label: 'Helper State',
    options: StreamHelperState.values,
    labelBuilder: (option) => option.name,
    description: 'Error also draws the error border, with or without helper text.',
  );

  final isDisabled = context.knobs.boolean(
    label: 'Disabled',
    description: 'When true, onPressed is null and the field ignores input.',
  );

  return Center(
    child: Padding(
      padding: EdgeInsets.all(spacing.lg),
      child: SizedBox(
        width: 320,
        child: _LanguageSelect(
          // A new value or new options from the knobs start the selection over.
          key: ValueKey((valueText, options.join(','))),
          initialValue: valueText,
          options: options,
          builder: (context, controller, value) => StreamSelectInput(
            style: style.style,
            labelText: labelText,
            valueText: value,
            hintText: hintText,
            leading: showLeading ? Icon(icons.language) : null,
            isOpen: controller.isOpen,
            helperText: helperText,
            helperState: helperState,
            onPressed: isDisabled || options.isEmpty ? null : controller.toggle,
          ),
        ),
      ),
    ),
  );
}

// =============================================================================
// Showcase
// =============================================================================

@widgetbook.UseCase(
  name: 'Showcase',
  type: StreamSelectInput,
  path: '[Components]/Common',
)
Widget buildStreamSelectInputShowcase(BuildContext context) {
  final colorScheme = context.streamColorScheme;
  final textTheme = context.streamTextTheme;
  final spacing = context.streamSpacing;

  return DefaultTextStyle(
    style: textTheme.bodyDefault.copyWith(color: colorScheme.textPrimary),
    child: SingleChildScrollView(
      padding: EdgeInsets.all(spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final _SelectInputStyle(:name, :style) in _SelectInputStyle.values) ...[
            _Section(
              label: name.toUpperCase(),
              caption: 'Placeholder, value, open, error and disabled in the $name style. Hover or tab to see the rings',
              children: [
                StreamSelectInput(style: style, hintText: 'Placeholder', onPressed: () {}),
                StreamSelectInput(style: style, valueText: 'English', onPressed: () {}),
                StreamSelectInput(style: style, valueText: 'English', isOpen: true, onPressed: () {}),
                StreamSelectInput(
                  style: style,
                  valueText: 'English',
                  helperText: 'This language is no longer available',
                  helperState: StreamHelperState.error,
                  onPressed: () {},
                ),
                StreamSelectInput(style: style, valueText: 'English'),
              ],
            ),
            SizedBox(height: spacing.xl),
          ],
          const _Section(
            label: 'WITH A MENU',
            caption: 'Opens a field-wide StreamAdaptiveMenuAnchor, or a sheet on phones; isOpen tracks the menu',
            children: [_MenuDemo()],
          ),
          SizedBox(height: spacing.xl),
          _Section(
            label: 'IN A FORM',
            caption: 'The horizontal padding, radius and text styles match StreamTextInput, so the two line up',
            children: [
              StreamTextInput(labelText: 'Name', hintText: 'Your name'),
              const _MenuDemo(),
            ],
          ),
        ],
      ),
    ),
  );
}

class _MenuDemo extends StatelessWidget {
  const _MenuDemo();

  @override
  Widget build(BuildContext context) {
    return _LanguageSelect(
      builder: (context, controller, value) => StreamSelectInput(
        labelText: 'Language',
        hintText: 'Choose a language',
        valueText: value,
        isOpen: controller.isOpen,
        onPressed: controller.toggle,
      ),
    );
  }
}

// =============================================================================
// Shared Widgets
// =============================================================================

// Opens the languages from the field the builder returns, and keeps the one
// picked.
class _LanguageSelect extends StatefulWidget {
  const _LanguageSelect({super.key, this.initialValue, this.options = _languages, required this.builder});

  final String? initialValue;
  final List<String> options;
  final Widget Function(BuildContext context, StreamAdaptiveMenuController controller, String? value) builder;

  @override
  State<_LanguageSelect> createState() => _LanguageSelectState();
}

class _LanguageSelectState extends State<_LanguageSelect> {
  late var _selected = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return StreamAdaptiveMenuAnchor(
      title: 'Language',
      // A field is a wide anchor, and a narrow menu under it reads as
      // belonging to something else.
      matchAnchorWidth: true,
      sections: [
        StreamMenuSection(
          entries: [
            for (final language in widget.options)
              StreamMenuEntry(
                label: language,
                selected: language == _selected,
                onSelected: () => setState(() => _selected = language),
              ),
          ],
        ),
      ],
      builder: (context, controller, child) => widget.builder(context, controller, _selected),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.caption, required this.children});

  final String label;
  final String caption;
  final List<Widget> children;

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
          constraints: const BoxConstraints(maxWidth: 400),
          padding: EdgeInsets.all(spacing.md),
          decoration: BoxDecoration(
            color: colorScheme.backgroundElevation1,
            borderRadius: BorderRadius.all(radius.lg),
            boxShadow: boxShadow.elevation1,
            border: Border.all(color: colorScheme.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing.md,
            children: [
              Text(caption, style: textTheme.captionDefault.copyWith(color: colorScheme.textSecondary)),
              ...children,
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
