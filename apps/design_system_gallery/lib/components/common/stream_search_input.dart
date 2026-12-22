import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final text = context.knobs.string(
    label: 'Text',
    description: 'The starting text, which shows the clear button when not empty.',
  );

  final hintText = context.knobs.string(
    label: 'Hint Text',
    initialValue: 'Search',
    description: 'The text shown while the input is empty.',
  );

  final enabled = context.knobs.boolean(
    label: 'Enabled',
    initialValue: true,
    description: 'Whether the input accepts text and shows the clear button.',
  );

  final readOnly = context.knobs.boolean(
    label: 'Read Only',
    description: 'Whether the text can be selected but not changed, while onTap still fires.',
  );

  final textInputAction = context.knobs.object.dropdown<TextInputAction>(
    label: 'Keyboard Action',
    options: const [TextInputAction.search, TextInputAction.done, TextInputAction.go],
    initialOption: TextInputAction.search,
    labelBuilder: (option) => option.name,
    description: 'The action button of the keyboard; pressing it calls onSubmitted.',
  );

  final maxLength = context.knobs.int.slider(
    label: 'Max Length',
    max: 80,
    description: 'Limits the text through inputFormatters, or no limit at 0.',
  );

  final corners = context.knobs.object.dropdown<_Corners>(
    label: 'Corners',
    options: _Corners.values,
    initialOption: _Corners.rounded,
    labelBuilder: (option) => option.name,
    description: 'Fully rounded by default, or square through the style of this input.',
  );

  return Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: _SearchInputPlayground(
        // A new starting text from the knob starts the input over.
        key: ValueKey(text),
        text: text,
        hintText: hintText,
        enabled: enabled,
        readOnly: readOnly,
        textInputAction: textInputAction,
        maxLength: maxLength,
        style: corners.style,
      ),
    ),
  );
}

enum _Corners {
  rounded(null),
  square(StreamTextInputStyle(borderRadius: BorderRadius.zero));

  const _Corners(this.style);

  final StreamTextInputStyle? style;
}

class _SearchInputPlayground extends StatefulWidget {
  const _SearchInputPlayground({
    super.key,
    required this.text,
    required this.hintText,
    required this.enabled,
    required this.readOnly,
    required this.textInputAction,
    required this.maxLength,
    required this.style,
  });

  final String text;
  final String hintText;
  final bool enabled;
  final bool readOnly;
  final TextInputAction textInputAction;
  final int maxLength;
  final StreamTextInputStyle? style;

  @override
  State<_SearchInputPlayground> createState() => _SearchInputPlaygroundState();
}

class _SearchInputPlaygroundState extends State<_SearchInputPlayground> {
  late final _controller = TextEditingController(text: widget.text);
  var _lastEvent = 'Type, clear, tap or submit to see the callbacks.';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _log(String event) => setState(() => _lastEvent = event);

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;
    final textTheme = context.streamTextTheme;
    final spacing = context.streamSpacing;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.sm,
      children: [
        StreamSearchInput(
          controller: _controller,
          hintText: widget.hintText,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          textInputAction: widget.textInputAction,
          inputFormatters: [
            if (widget.maxLength > 0) LengthLimitingTextInputFormatter(widget.maxLength),
          ],
          style: widget.style,
          onChanged: (value) => _log('onChanged: "$value"'),
          onSubmitted: (value) => _log('onSubmitted: "$value"'),
          onTap: () => _log('onTap'),
        ),
        Text(_lastEvent, style: textTheme.captionDefault.copyWith(color: colorScheme.textSecondary)),
      ],
    );
  }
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
          _Section(
            label: 'CUSTOM STYLE',
            caption: 'A style overrides the look of one input, here with square corners',
            child: StreamSearchInput(
              hintText: 'Search',
              style: const StreamTextInputStyle(borderRadius: BorderRadius.zero),
            ),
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
