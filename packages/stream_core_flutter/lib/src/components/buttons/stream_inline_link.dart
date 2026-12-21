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
    StreamInlineLinkStyle? style,
  }) : props = .new(
         label: label,
         onPressed: onPressed,
         focusNode: focusNode,
         autofocus: autofocus,
         style: style,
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
    this.style,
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

  /// The style of this link.
  ///
  /// Each property falls back to [StreamInlineLinkThemeData.style], and then to the design system default.
  final StreamInlineLinkStyle? style;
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
    // A new focus node rebuilds the FocusableActionDetector and the mouse
    // region in it (they are keyed on the node). A removed region never reports
    // the mouse leaving, so drop the old hover and focus.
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
    final style = props.style;
    final themeStyle = context.streamInlineLinkTheme.style;
    final defaults = _StreamInlineLinkStyleDefaults(context);

    final states = <WidgetState>{
      if (!_enabled) .disabled,
      if (_enabled && _hovered) .hovered,
      if (_enabled && _focused) .focused,
      if (_enabled && _pressed) .pressed,
    };

    final effectiveForegroundColor = style?.foregroundColor ?? themeStyle?.foregroundColor ?? defaults.foregroundColor;
    final effectiveTextStyle = style?.textStyle ?? themeStyle?.textStyle ?? defaults.textStyle;

    final foregroundColor = effectiveForegroundColor.resolve(states);
    final textStyle = effectiveTextStyle.resolve(states) ?? const TextStyle();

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
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate()),
          // Enter maps to this intent instead of ActivateIntent on the web.
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _activate()),
        },
        // Hover follows the mouse whether or not the app shows hover
        // highlights, as the underline is how the link answers it.
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: GestureDetector(
            onTap: props.onPressed,
            onTapDown: _enabled ? (_) => _setPressed(true) : null,
            onTapUp: _enabled ? (_) => _setPressed(false) : null,
            onTapCancel: _enabled ? () => _setPressed(false) : null,
            excludeFromSemantics: true,
            child: DefaultTextStyle.merge(
              style: textStyle.copyWith(color: foregroundColor, decorationColor: foregroundColor),
              child: props.label,
            ),
          ),
        ),
      ),
    );
  }
}

// Default style values for [StreamInlineLink].
class _StreamInlineLinkStyleDefaults extends StreamInlineLinkStyle {
  _StreamInlineLinkStyleDefaults(this._context);

  final BuildContext _context;

  late final StreamColorScheme _colorScheme = _context.streamColorScheme;
  late final StreamTextTheme _textTheme = _context.streamTextTheme;

  @override
  WidgetStateProperty<Color?> get foregroundColor => .fromMap({
    WidgetState.disabled: _colorScheme.textDisabled,
    WidgetState.any: _colorScheme.textLink,
  });

  @override
  WidgetStateProperty<TextStyle?> get textStyle {
    final link = _textTheme.captionLinkEmphasis.copyWith(decoration: .none);

    return .fromMap({
      WidgetState.disabled: link,
      WidgetState.hovered | WidgetState.focused | WidgetState.pressed: link.copyWith(decoration: .underline),
      WidgetState.any: link,
    });
  }
}
