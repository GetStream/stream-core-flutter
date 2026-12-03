import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/chat.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

// =============================================================================
// Playground
// =============================================================================

@widgetbook.UseCase(
  name: 'Playground',
  type: StreamMessageMetadata,
  path: '[Components]/Message',
)
Widget buildStreamMessageMetadataPlayground(BuildContext context) {
  final timestamp = context.knobs.string(
    label: 'Timestamp',
    initialValue: '09:41',
    description: 'The timestamp text displayed in the metadata row.',
  );

  final showStatus = context.knobs.boolean(
    label: 'Show Status',
    initialValue: true,
    description: 'Whether to show a delivery status icon.',
  );

  final statusOption = context.knobs.object.dropdown<_StatusOption>(
    label: 'Status',
    options: _StatusOption.values,
    initialOption: _StatusOption.delivered,
    labelBuilder: (option) => option.label,
    description: 'The delivery status to display.',
  );

  final showUsername = context.knobs.boolean(
    label: 'Show Username',
    initialValue: true,
    description: 'Whether to show the sender username.',
  );

  final username = context.knobs.string(
    label: 'Username',
    initialValue: 'Alice',
    description: 'The username text.',
  );

  final showMark = context.knobs.boolean(
    label: 'Show Mark',
    description: 'Whether to show a mark such as "Played by 3".',
  );

  final markText = context.knobs.string(
    label: 'Mark Text',
    initialValue: 'Played by 3',
    description: 'The mark text.',
  );

  final showEdited = context.knobs.boolean(
    label: 'Show Edited',
    initialValue: true,
    description: 'Whether to show the edited indicator.',
  );

  final editedText = context.knobs.string(
    label: 'Edited Text',
    initialValue: 'Edited',
    description: 'The edited indicator text.',
  );

  final spacing = context.knobs.double.slider(
    label: 'Spacing',
    initialValue: 8,
    max: 24,
    divisions: 24,
    description: 'Gap between main elements. Overrides theme when set.',
  );

  final minHeight = context.knobs.double.slider(
    label: 'Min Height',
    initialValue: 24,
    min: 16,
    max: 48,
    divisions: 32,
    description: 'Minimum height of the metadata row.',
  );

  final alignment = context.knobs.object.dropdown<StreamMessageAlignment>(
    label: 'Alignment',
    options: StreamMessageAlignment.values,
    initialOption: StreamMessageAlignment.end,
    labelBuilder: (v) => switch (v) {
      .start => 'start (incoming)',
      .end => 'end (outgoing)',
    },
    description: 'Which side the message sits on. An end-aligned row is reversed.',
  );

  final presentation = context.knobs.object.dropdown<StreamMessagePresentation>(
    label: 'Presentation',
    options: StreamMessagePresentation.values,
    initialOption: StreamMessagePresentation.standard,
    labelBuilder: (v) => v.name,
    description:
        'What the message is drawn on. Preview (the long-press actions modal) sits above a '
        'scrim, so metadata switches to textOnAccent.',
  );

  final accentPrimary = context.streamColorScheme.accentPrimary;

  Widget child = StreamMessageMetadata(
    timestamp: Text(timestamp),
    status: showStatus ? Icon(statusOption.iconData) : null,
    username: showUsername ? Text(username) : null,
    mark: showMark ? Text(markText) : null,
    edited: showEdited ? Text(editedText) : null,
    style: StreamMessageMetadataStyle.from(
      spacing: spacing,
      minHeight: minHeight,
    ),
  );

  if (showStatus && statusOption == _StatusOption.read) {
    child = StreamMessageItemTheme(
      data: StreamMessageItemThemeData(
        metadata: StreamMessageMetadataStyle.from(statusColor: accentPrimary),
      ),
      child: child,
    );
  }

  return _PresentationBackdrop(
    presentation: presentation,
    child: Center(
      child: StreamMessageLayout(
        data: StreamMessageLayoutData(
          alignment: alignment,
          presentation: presentation,
        ),
        child: child,
      ),
    ),
  );
}

// =============================================================================
// Showcase
// =============================================================================

@widgetbook.UseCase(
  name: 'Showcase',
  type: StreamMessageMetadata,
  path: '[Components]/Message',
)
Widget buildStreamMessageMetadataShowcase(BuildContext context) {
  final colorScheme = context.streamColorScheme;
  final textTheme = context.streamTextTheme;

  return DefaultTextStyle(
    style: textTheme.bodyDefault.copyWith(color: colorScheme.textPrimary),
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          _SlotCombinationsSection(),
          _MessageMarkSection(),
          _DeliveryStatusSection(),
          _PresentationSection(),
          _RealWorldSection(),
          _ThemeOverrideSection(),
        ],
      ),
    ),
  );
}

// =============================================================================
// Showcase Sections
// =============================================================================

class _SlotCombinationsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Section(
      label: 'SLOT COMBINATIONS',
      description: 'Each slot can be shown or hidden independently.',
      children: [
        _ExampleCard(
          label: 'Timestamp only',
          child: StreamMessageMetadata(timestamp: const Text('09:41')),
        ),
        _ExampleCard(
          label: 'Timestamp + username',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            username: const Text('Alice'),
          ),
        ),
        _ExampleCard(
          label: 'Timestamp + status',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            status: const Icon(StreamIconData.checks),
          ),
        ),
        _ExampleCard(
          label: 'Timestamp + edited',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            edited: const Text('Edited'),
          ),
        ),
        _ExampleCard(
          label: 'Mark + status',
          child: StreamMessageLayout(
            data: const StreamMessageLayoutData(alignment: StreamMessageAlignment.end),
            child: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              status: const Icon(StreamIconData.checks),
              mark: const Text('Played by 3'),
            ),
          ),
        ),
        _ExampleCard(
          label: 'All slots',
          child: StreamMessageLayout(
            data: const StreamMessageLayoutData(alignment: StreamMessageAlignment.end),
            child: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              status: const Icon(StreamIconData.checks),
              username: const Text('Alice'),
              mark: const Text('Played'),
              edited: const Text('Edited'),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeliveryStatusSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final accentPrimary = context.streamColorScheme.accentPrimary;

    return _Section(
      label: 'DELIVERY STATUS',
      description: 'Status progresses from sending → sent → delivered → read.',
      children: [
        _ExampleCard(
          label: 'Sending',
          subtitle: 'Clock icon while message is in transit.',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            status: const Icon(StreamIconData.clock),
          ),
        ),
        _ExampleCard(
          label: 'Sent',
          subtitle: 'Single checkmark after server acknowledgement.',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            status: const Icon(StreamIconData.checkmark),
          ),
        ),
        _ExampleCard(
          label: 'Delivered',
          subtitle: 'Double checkmark when received by recipient.',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            status: const Icon(StreamIconData.checks),
          ),
        ),
        _ExampleCard(
          label: 'Read',
          subtitle: 'Accent-colored double checkmark when read.',
          child: StreamMessageItemTheme(
            data: StreamMessageItemThemeData(
              metadata: StreamMessageMetadataStyle.from(statusColor: accentPrimary),
            ),
            child: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              status: const Icon(StreamIconData.checks),
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageMarkSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Section(
      label: 'MESSAGE MARK',
      description:
          'A mark such as "Played by 3", set apart from the rest of the row by a dot. '
          'An outgoing row reads in reverse, so the mark leads it.',
      children: [
        _ExampleCard(
          label: 'Outgoing, one other member',
          child: _MarkExample(
            alignment: StreamMessageAlignment.end,
            bubbleText: 'Voice message',
            metadata: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              status: const Icon(StreamIconData.checks),
              mark: const Text('Played'),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Outgoing, group',
          child: _MarkExample(
            alignment: StreamMessageAlignment.end,
            bubbleText: 'Voice message',
            metadata: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              status: const Icon(StreamIconData.checks),
              mark: const Text('Played by 3'),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Outgoing, with username and edited',
          child: _MarkExample(
            alignment: StreamMessageAlignment.end,
            bubbleText: 'Video',
            metadata: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              status: const Icon(StreamIconData.checks),
              username: const Text('You'),
              mark: const Text('Played by 99+'),
              edited: const Text('Edited'),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Incoming, with username and edited',
          child: _MarkExample(
            alignment: StreamMessageAlignment.start,
            bubbleText: 'Voice message',
            metadata: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              username: const Text('Alice'),
              mark: const Text('Played'),
              edited: const Text('Edited'),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Right-to-left',
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: _MarkExample(
              alignment: StreamMessageAlignment.end,
              bubbleText: 'رسالة صوتية',
              metadata: StreamMessageMetadata(
                timestamp: const Text('09:41'),
                status: const Icon(StreamIconData.checks),
                mark: const Text('Played by 2'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MarkExample extends StatelessWidget {
  const _MarkExample({
    required this.alignment,
    required this.bubbleText,
    required this.metadata,
  });

  final StreamMessageAlignment alignment;
  final String bubbleText;
  final Widget metadata;

  @override
  Widget build(BuildContext context) {
    final crossAxisAlignment = switch (alignment) {
      .start => CrossAxisAlignment.start,
      .end => CrossAxisAlignment.end,
    };

    return StreamMessageLayout(
      data: StreamMessageLayoutData(alignment: alignment),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: crossAxisAlignment,
          spacing: 4,
          children: [
            StreamMessageBubble(child: StreamMessageText(bubbleText)),
            metadata,
          ],
        ),
      ),
    );
  }
}

class _PresentationSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const _Section(
      label: 'PRESENTATION',
      description:
          'StreamMessageLayoutData.presentation tells metadata what the message is drawn on. '
          'A preview — the long-press actions modal — sits above backgroundScrim, so username, '
          'timestamp, edited and status resolve to textOnAccent instead of textSecondary / textTertiary.',
      children: [
        _ExampleCard(
          label: 'Standard (inline)',
          subtitle: 'Rendered in the message list, on the app background.',
          child: _PresentationExample(presentation: StreamMessagePresentation.standard),
        ),
        _ExampleCard(
          label: 'Preview (above a scrim)',
          subtitle: 'Metadata turns white so it stays legible on the scrim.',
          child: _PresentationExample(presentation: StreamMessagePresentation.preview),
        ),
      ],
    );
  }
}

class _PresentationExample extends StatelessWidget {
  const _PresentationExample({required this.presentation});

  final StreamMessagePresentation presentation;

  @override
  Widget build(BuildContext context) {
    final radius = context.streamRadius;

    return _PresentationBackdrop(
      presentation: presentation,
      borderRadius: BorderRadius.all(radius.md),
      padding: const EdgeInsets.all(16),
      child: StreamMessageLayout(
        data: StreamMessageLayoutData(presentation: presentation),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            StreamMessageBubble(
              child: StreamMessageText('Meeting at 3 PM today.'),
            ),
            StreamMessageMetadata(
              timestamp: const Text('09:41'),
              username: const Text('Alice'),
              edited: const Text('Edited'),
              status: const Icon(StreamIconData.checks),
            ),
          ],
        ),
      ),
    );
  }
}

class _RealWorldSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;

    return _Section(
      label: 'REAL-WORLD EXAMPLES',
      description: 'Metadata shown beneath message bubbles.',
      children: [
        _ExampleCard(
          label: 'Incoming message',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              StreamMessageBubble(
                child: StreamMessageText('Has anyone tried the new Flutter update?'),
              ),
              StreamMessageMetadata(
                timestamp: const Text('09:41'),
                username: const Text('Bob'),
              ),
            ],
          ),
        ),
        _ExampleCard(
          label: 'Incoming message (edited)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              StreamMessageBubble(
                child: StreamMessageText('I think the new APIs are much better now'),
              ),
              StreamMessageMetadata(
                timestamp: const Text('09:38'),
                username: const Text('Charlie'),
                edited: const Text('Edited'),
              ),
            ],
          ),
        ),
        _ExampleCard(
          label: 'Outgoing message (sending)',
          child: StreamMessageLayout(
            data: const StreamMessageLayoutData(
              alignment: StreamMessageAlignment.end,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  StreamMessageBubble(
                    child: StreamMessageText('Let me check that real quick'),
                  ),
                  StreamMessageMetadata(
                    timestamp: const Text('09:42'),
                    status: const Icon(StreamIconData.clock),
                  ),
                ],
              ),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Outgoing message (read)',
          child: StreamMessageLayout(
            data: const StreamMessageLayoutData(
              alignment: StreamMessageAlignment.end,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  StreamMessageBubble(
                    child: StreamMessageText('Sure, I can help with that!'),
                  ),
                  StreamMessageItemTheme(
                    data: StreamMessageItemThemeData(
                      metadata: StreamMessageMetadataStyle.from(
                        statusColor: colorScheme.accentPrimary,
                      ),
                    ),
                    child: StreamMessageMetadata(
                      timestamp: const Text('09:40'),
                      status: const Icon(StreamIconData.checks),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Outgoing message (read + edited)',
          child: StreamMessageLayout(
            data: const StreamMessageLayoutData(
              alignment: StreamMessageAlignment.end,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  StreamMessageBubble(
                    child: StreamMessageText('Actually, let me rephrase that'),
                  ),
                  StreamMessageItemTheme(
                    data: StreamMessageItemThemeData(
                      metadata: StreamMessageMetadataStyle.from(
                        statusColor: colorScheme.accentPrimary,
                      ),
                    ),
                    child: StreamMessageMetadata(
                      timestamp: const Text('09:40'),
                      status: const Icon(StreamIconData.checks),
                      edited: const Text('Edited'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThemeOverrideSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _Section(
      label: 'THEME OVERRIDES',
      description: 'Per-instance overrides via StreamMessageItemTheme.',
      children: [
        _ExampleCard(
          label: 'Custom username color',
          child: StreamMessageItemTheme(
            data: StreamMessageItemThemeData(
              metadata: StreamMessageMetadataStyle.from(
                usernameColor: Colors.deepPurple,
              ),
            ),
            child: StreamMessageMetadata(
              timestamp: const Text('09:41'),
              username: const Text('Alice'),
            ),
          ),
        ),
        _ExampleCard(
          label: 'Custom spacing',
          subtitle: 'Wider gap (16) between elements.',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            username: const Text('Alice'),
            status: const Icon(StreamIconData.checkmark),
            edited: const Text('Edited'),
            style: StreamMessageMetadataStyle.from(spacing: 16),
          ),
        ),
        _ExampleCard(
          label: 'Compact',
          subtitle: 'Tighter spacing (4) and smaller min height (20).',
          child: StreamMessageMetadata(
            timestamp: const Text('09:41'),
            username: const Text('Alice'),
            style: StreamMessageMetadataStyle.from(spacing: 4, minHeight: 20),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// Helper Widgets
// =============================================================================

class _Section extends StatelessWidget {
  const _Section({
    required this.label,
    required this.children,
    this.description,
  });

  final String label;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;
    final textTheme = context.streamTextTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            _SectionLabel(label: label),
            if (description case final desc?)
              Text(
                desc,
                style: textTheme.metadataDefault.copyWith(
                  color: colorScheme.textTertiary,
                ),
              ),
          ],
        ),
        ...children,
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
    return Text(
      label,
      style: textTheme.metadataEmphasis.copyWith(
        letterSpacing: 1.2,
        color: colorScheme.accentPrimary,
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.label,
    required this.child,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;
    final radius = context.streamRadius;
    final textTheme = context.streamTextTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.backgroundApp,
        borderRadius: BorderRadius.all(radius.md),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.all(radius.md),
        border: Border.all(color: colorScheme.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                label,
                style: textTheme.metadataEmphasis.copyWith(
                  color: colorScheme.textSecondary,
                ),
              ),
              if (subtitle case final sub?)
                Text(
                  sub,
                  style: textTheme.metadataDefault.copyWith(
                    color: colorScheme.textTertiary,
                  ),
                ),
            ],
          ),
          child,
        ],
      ),
    );
  }
}

/// Paints what a message sits on for the given [presentation]: the app
/// background for `standard`, and the app background behind a scrim for
/// `preview`, mirroring the long-press message-actions modal.
///
/// Fills the space it is given, so the scrim reads as the whole backdrop
/// rather than a box behind the component.
class _PresentationBackdrop extends StatelessWidget {
  const _PresentationBackdrop({
    required this.presentation,
    required this.child,
    this.borderRadius,
    this.padding = EdgeInsets.zero,
  });

  final StreamMessagePresentation presentation;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;

    final scrim = switch (presentation) {
      StreamMessagePresentation.standard => null,
      StreamMessagePresentation.preview => colorScheme.backgroundScrim,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.backgroundApp,
        borderRadius: borderRadius,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scrim,
          borderRadius: borderRadius,
        ),
        child: Padding(
          padding: padding,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

// =============================================================================
// Status Icon Options (for Playground knobs)
// =============================================================================

enum _StatusOption {
  sending('Sending', StreamIconData.clock),
  sent('Sent', StreamIconData.checkmark),
  delivered('Delivered', StreamIconData.checks),
  read('Read', StreamIconData.checks);

  const _StatusOption(this.label, this.iconData);

  final String label;
  final IconData iconData;
}
