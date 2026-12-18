import 'package:flutter/widgets.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_inline_link_theme.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/semantics/stream_text_theme.dart';
import '../../theme/stream_theme_extensions.dart';

/// A short piece of link text that runs an action when tapped.
///
/// Unlike a button, it takes only the height of its text, so it fits inside a line of text or a compact header. It
/// responds to taps, the keyboard and screen readers, and is disabled while `onPressed` is null.
///
/// {@tool snippet}
///
/// A link that opens the rest of a list:
///
/// ```dart
/// StreamInlineLink(
///   label: const Text('See all'),
///   onPressed: showAll,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamInlineLinkTheme], for customizing the appearance.
///  * [StreamButton], for an action that stands on its own.
class StreamInlineLink extends StatelessWidget {
  /// Creates an inline link.
  StreamInlineLink({
    super.key,
    required Widget label,
    VoidCallback? onPressed,
    FocusNode? focusNode,
    bool autofocus = false,
  }) : props = .new(
         label: label,
         onPressed: onPressed,
         focusNode: focusNode,
         autofocus: autofocus,
       );

  /// The properties that configure this inline link.
  final StreamInlineLinkProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).inlineLink;
    if (builder != null) return builder(context, props);
    return DefaultStreamInlineLink(props: props);
  }
}

/// Properties for configuring a [StreamInlineLink].
///
/// This class holds all the configuration options for an inline link,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamInlineLink], which uses these properties.
///  * [DefaultStreamInlineLink], the default implementation.
@immutable
final class StreamInlineLinkProps {
  /// Creates properties for an inline link.
  const StreamInlineLinkProps({
    required this.label,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// The text of the link.
  ///
  /// Typically a [Text]; the link provides its text style.
  final Widget label;

  /// Called when the link is tapped or activated with the keyboard.
  ///
  /// When null, the link is disabled.
  final VoidCallback? onPressed;

  /// The focus node of the link, or null to use one of its own.
  final FocusNode? focusNode;

  /// Whether the link takes the focus when it is first shown.
  final bool autofocus;
}

/// The default implementation of [StreamInlineLink].
///
/// See also:
///
///  * [StreamInlineLink], the public API widget.
///  * [StreamInlineLinkProps], which configures this widget.
class DefaultStreamInlineLink extends StatefulWidget {
  /// Creates a default inline link with the given [props].
  const DefaultStreamInlineLink({super.key, required this.props});

  /// The properties that configure this inline link.
  final StreamInlineLinkProps props;

  @override
  State<DefaultStreamInlineLink> createState() => _DefaultStreamInlineLinkState();
}

class _DefaultStreamInlineLinkState extends State<DefaultStreamInlineLink> {
  var _hovered = false;
  var _focused = false;
  var _pressed = false;

  StreamInlineLinkProps get props => widget.props;

  bool get _enabled => props.onPressed != null;

  @override
  void didUpdateWidget(DefaultStreamInlineLink oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled) _pressed = false;
    // A new focus node rebuilds the FocusableActionDetector (it is keyed on the
    // node), which reports hover and focus afresh, so drop the old highlights.
    if (oldWidget.props.focusNode != props.focusNode) {
      _hovered = false;
      _focused = false;
    }
  }

  void _activate() => props.onPressed?.call();

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.streamInlineLinkTheme;
    final defaults = _StreamInlineLinkThemeDefaults(context);

    final states = <WidgetState>{
      if (!_enabled) WidgetState.disabled,
      if (_enabled && _hovered) WidgetState.hovered,
      if (_enabled && _focused) WidgetState.focused,
      if (_enabled && _pressed) WidgetState.pressed,
    };

    final defaultTextStyle = defaults.textStyle.resolve(states);
    final effectiveTextStyle = defaultTextStyle?.merge(theme.textStyle?.resolve(states));

    return Semantics(
      link: true,
      enabled: _enabled,
      onTap: props.onPressed,
      child: FocusableActionDetector(
        key: ObjectKey(props.focusNode),
        enabled: _enabled,
        focusNode: props.focusNode,
        autofocus: props.autofocus,
        mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate()),
          // Enter maps to this intent instead of ActivateIntent on the web.
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _activate()),
        },
        child: GestureDetector(
          onTap: props.onPressed,
          onTapDown: _enabled ? (_) => _setPressed(true) : null,
          onTapUp: _enabled ? (_) => _setPressed(false) : null,
          onTapCancel: _enabled ? () => _setPressed(false) : null,
          excludeFromSemantics: true,
          child: DefaultTextStyle.merge(
            style: effectiveTextStyle,
            child: props.label,
          ),
        ),
      ),
    );
  }
}

// Default theme values for [StreamInlineLink].
class _StreamInlineLinkThemeDefaults extends StreamInlineLinkThemeData {
  _StreamInlineLinkThemeDefaults(this._context);

  final BuildContext _context;

  late final StreamColorScheme _colorScheme = _context.streamColorScheme;
  late final StreamTextTheme _textTheme = _context.streamTextTheme;

  @override
  WidgetStateProperty<TextStyle?> get textStyle => .resolveWith((states) {
    final base = _textTheme.captionLinkEmphasis;
    if (states.contains(WidgetState.disabled)) return base.copyWith(color: _colorScheme.textDisabled);

    final highlighted =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed);
    return base.copyWith(
      color: _colorScheme.textLink,
      decoration: highlighted ? TextDecoration.underline : TextDecoration.none,
      decorationColor: _colorScheme.textLink,
    );
  });
}
