import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_button_theme.dart';
import '../../theme/components/stream_search_input_theme.dart';
import '../../theme/components/stream_text_input_theme.dart';
import '../../theme/primitives/stream_radius.dart';
import '../../theme/primitives/stream_spacing.dart';
import '../../theme/stream_theme_extensions.dart';
import '../buttons/stream_button.dart';
import 'stream_text_input.dart';

/// A text field for typing a search.
///
/// Shows a search icon before the text and, while the text is editable and not empty, a button after it that clears
/// it. Without a `controller`, the input keeps its own text.
///
/// {@tool snippet}
///
/// Search as the user types:
///
/// ```dart
/// StreamSearchInput(
///   controller: searchController,
///   onChanged: search,
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamSearchInputTheme], for customizing the appearance.
///  * [StreamTextInput], for other kinds of text.
class StreamSearchInput extends StatelessWidget {
  /// Creates a search input.
  StreamSearchInput({
    super.key,
    TextEditingController? controller,
    FocusNode? focusNode,
    String? hintText,
    bool enabled = true,
    bool autofocus = false,
    bool readOnly = false,
    List<TextInputFormatter>? inputFormatters,
    TextInputAction textInputAction = .search,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    GestureTapCallback? onTap,
    StreamTextInputStyle? style,
  }) : props = .new(
         controller: controller,
         focusNode: focusNode,
         hintText: hintText,
         enabled: enabled,
         autofocus: autofocus,
         readOnly: readOnly,
         inputFormatters: inputFormatters,
         textInputAction: textInputAction,
         onChanged: onChanged,
         onSubmitted: onSubmitted,
         onTap: onTap,
         style: style,
       );

  /// The properties that configure this search input.
  final StreamSearchInputProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).searchInput;
    if (builder != null) return builder(context, props);
    return DefaultStreamSearchInput(props: props);
  }
}

/// Properties for configuring a [StreamSearchInput].
///
/// This class holds all the configuration options for a search input,
/// allowing them to be passed through the [StreamComponentFactory].
///
/// See also:
///
///  * [StreamSearchInput], which uses these properties.
///  * [DefaultStreamSearchInput], the default implementation.
@immutable
final class StreamSearchInputProps {
  /// Creates properties for a search input.
  const StreamSearchInputProps({
    this.controller,
    this.focusNode,
    this.hintText,
    this.enabled = true,
    this.autofocus = false,
    this.readOnly = false,
    this.inputFormatters,
    this.textInputAction = .search,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.style,
  });

  /// The controller of the searched text, or null to keep the text in the input.
  final TextEditingController? controller;

  /// The focus node of the text field, or null to use one of its own.
  final FocusNode? focusNode;

  /// The text shown while the input is empty.
  ///
  /// Defaults to [MaterialLocalizations.searchFieldLabel].
  final String? hintText;

  /// Whether the input accepts text.
  ///
  /// A disabled input is dimmed and shows no clear button.
  final bool enabled;

  /// Whether the text field takes the focus when it is first shown.
  final bool autofocus;

  /// Whether the text can be selected but not changed.
  ///
  /// A read-only input still calls [onTap], so it can open a search
  /// elsewhere. It shows no clear button.
  final bool readOnly;

  /// Formatters that check or change the text as it is typed.
  ///
  /// When null, leading whitespace is ignored. Pass an empty list to accept any text.
  final List<TextInputFormatter>? inputFormatters;

  /// The action button of the keyboard.
  ///
  /// Defaults to [TextInputAction.search].
  final TextInputAction textInputAction;

  /// Called when the user changes the text, including with an empty string when the clear button clears it.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the text from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Called when the user taps the text field.
  final GestureTapCallback? onTap;

  /// Overrides for the look of this input, merged over the theme.
  final StreamTextInputStyle? style;
}

/// The default implementation of [StreamSearchInput].
///
/// See also:
///
///  * [StreamSearchInput], the public API widget.
///  * [StreamSearchInputProps], which configures this widget.
class DefaultStreamSearchInput extends StatefulWidget {
  /// Creates a default search input with the given [props].
  const DefaultStreamSearchInput({super.key, required this.props});

  /// The properties that configure this search input.
  final StreamSearchInputProps props;

  @override
  State<DefaultStreamSearchInput> createState() => _DefaultStreamSearchInputState();
}

class _DefaultStreamSearchInputState extends State<DefaultStreamSearchInput> {
  static final _clearButtonSize = StreamButtonSize.large.value;

  // The clear button overlaps the field's default 1px border.
  static const _borderWidth = 1.0;

  TextEditingController? _controller;
  FocusNode? _focusNode;

  StreamSearchInputProps get props => widget.props;

  TextEditingController get _effectiveController => props.controller ?? (_controller ??= TextEditingController());

  FocusNode get _effectiveFocusNode => props.focusNode ?? (_focusNode ??= FocusNode());

  void _clear() {
    _effectiveController.clear();
    // The clear button goes away with the text, so the field takes its focus.
    _effectiveFocusNode.requestFocus();
    props.onChanged?.call('');
  }

  @override
  void dispose() {
    _focusNode?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = context.streamIcons;
    final spacing = context.streamSpacing;
    final localizations = MaterialLocalizations.of(context);

    final theme = context.streamSearchInputTheme;
    final defaults = _StreamSearchInputThemeDefaults(context);
    final effectiveStyle = defaults.style.merge(theme.style).merge(props.style);

    final canClear = props.enabled && !props.readOnly;

    return ListenableBuilder(
      listenable: _effectiveController,
      builder: (context, _) {
        final showsClear = canClear && _effectiveController.text.isNotEmpty;

        // Without the clear button, the text needs room after it too, unless
        // the padding was overridden.
        final hasCustomPadding = theme.style?.contentPadding != null || props.style?.contentPadding != null;
        final style = switch (showsClear || hasCustomPadding) {
          true => effectiveStyle,
          false => effectiveStyle.copyWith(contentPadding: EdgeInsetsDirectional.symmetric(horizontal: spacing.md)),
        };

        return StreamTextInput(
          controller: _effectiveController,
          focusNode: _effectiveFocusNode,
          enabled: props.enabled,
          autofocus: props.autofocus,
          readOnly: props.readOnly,
          hintText: props.hintText ?? localizations.searchFieldLabel,
          inputFormatters: props.inputFormatters,
          textInputAction: props.textInputAction,
          textCapitalization: .none,
          onChanged: props.onChanged,
          onSubmitted: props.onSubmitted,
          onTap: props.onTap,
          style: style,
          leading: Icon(icons.search),
          trailing: switch (showsClear) {
            // Overlaps the field's border so the button sits flush with the
            // field's edge without making the field taller.
            true => SizedBox(
              width: _clearButtonSize - _borderWidth,
              height: _clearButtonSize - 2 * _borderWidth,
              child: OverflowBox(
                alignment: AlignmentDirectional.centerStart,
                maxWidth: _clearButtonSize,
                maxHeight: _clearButtonSize,
                child: StreamButton.icon(
                  icon: Icon(icons.xCircle),
                  style: .secondary,
                  type: .ghost,
                  size: .large,
                  themeStyle: const StreamButtonThemeStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  tooltip: localizations.clearButtonTooltip,
                  onPressed: _clear,
                ),
              ),
            ),
            false => null,
          },
        );
      },
    );
  }
}

// Default theme values for [StreamSearchInput].
class _StreamSearchInputThemeDefaults extends StreamSearchInputThemeData {
  _StreamSearchInputThemeDefaults(this._context);

  final BuildContext _context;

  late final StreamSpacing _spacing = _context.streamSpacing;
  late final StreamRadius _radius = _context.streamRadius;

  @override
  StreamTextInputStyle get style => StreamTextInputStyle(
    borderRadius: BorderRadius.all(_radius.max),
    contentPadding: EdgeInsetsDirectional.only(start: _spacing.md),
    constraints: BoxConstraints(minHeight: StreamButtonSize.large.value),
  );
}
