// flutter_markdown_plus is still built on Flutter's own Material library.
// ignore: migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';
import 'package:stream_core/stream_core.dart' show findLinkAt;

import '../../factory/stream_component_factory.dart';
import '../../theme/components/stream_message_item_theme.dart';
import '../../theme/components/stream_message_style_property.dart';
import '../../theme/components/stream_message_text_theme.dart';
import '../../theme/primitives/stream_colors.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/semantics/stream_text_theme.dart';
import '../../theme/stream_theme_extensions.dart';
import '../accessories/stream_emoji.dart';
import '../common/stream_network_image.dart';
import '../message_layout/stream_message_layout.dart';

/// The default protocol prefix used to identify mention links.
///
/// Links with this scheme (e.g., `[text](mention:id)`) are treated as
/// mentions rather than regular links. A mention type qualifier can follow
/// the scheme to distinguish kinds, e.g. `[text](mention-role:id)`. Bare
/// `mention:` is treated as a user mention.
const kStreamMentionScheme = 'mention';

/// The mention kind carried by a mention link.
///
/// Encoded as the optional suffix on the mention URL scheme: `mention-user:`,
/// `mention-channel:`, `mention-here:`, `mention-role:`, `mention-group:`. A
/// bare `mention:` scheme resolves to [user].
///
/// Defined as a Dart extension type over [String] so the same value flows
/// through the markdown URL, the [md.Element] attribute, and callbacks
/// without wrapper allocations. The set is closed — only the five constants
/// declared on this type are recognised by the markdown mention parser.
extension type const StreamMentionType(String _) implements String {
  /// A mention referencing a single user.
  static const user = StreamMentionType('user');

  /// A channel-wide broadcast mention, e.g. `@channel`.
  static const channel = StreamMentionType('channel');

  /// A broadcast mention targeting online channel members, e.g. `@here`.
  static const here = StreamMentionType('here');

  /// A mention referencing a role, e.g. `@admin`.
  static const role = StreamMentionType('role');

  /// A mention referencing a named group of users.
  static const group = StreamMentionType('group');
}

/// Callback fired when a user-type mention link is tapped.
///
/// [displayText] is the raw display text from the link
/// (e.g., `'@Alice'` from `[@Alice](mention:user123)`).
/// [id] is the mention identifier (the URL-decoded portion after the
/// `mention:` scheme, or that portion as written if it isn't valid
/// percent-encoding).
///
/// Only invoked for user-type mentions. To handle the full set of mention
/// kinds (channel / here / role / group) in a single callback, use
/// [MarkdownTapAnyMentionCallback].
typedef MarkdownTapMentionCallback = void Function(String displayText, String id);

/// Callback fired when any mention link is tapped.
///
/// [displayText] is the raw display text from the link.
/// [type] is the mention kind decoded from the URL scheme.
/// [id] is the URL-decoded payload following the scheme, or the payload as
/// written if it isn't valid percent-encoding.
typedef MarkdownTapAnyMentionCallback =
    void Function(
      String displayText,
      StreamMentionType type,
      String id,
    );

/// Decides whether a markdown [image] in a [StreamMessageText] is shown as an image.
///
/// See also:
///
///  * [StreamMessageTextProps.showImage], which takes this.
typedef StreamMarkdownImagePredicate = bool Function(StreamMarkdownImage image);

/// A markdown image in a [StreamMessageText].
///
/// For `![a cat](https://example.com/cat.png "Our cat")`, [uri] is the address,
/// [alt] is `a cat` and [title] is `Our cat`.
///
/// See also:
///
///  * [StreamMessageTextProps.showImage], which decides whether it is shown as an image.
@immutable
final class StreamMarkdownImage {
  /// Creates a description of a markdown image.
  const StreamMarkdownImage({required this.uri, this.alt = '', this.title});

  /// The address of the image, without its fragment (`#…`).
  ///
  /// The same address that [StreamMessageTextProps.imageBuilder] receives.
  final Uri uri;

  /// The image's alt text, or empty if it has none.
  final String alt;

  /// The image's title, if it has one.
  ///
  /// Unlike [alt], the title passed to [StreamMessageTextProps.imageBuilder] and [StreamMessageTextProps.onTapLink] is
  /// HTML-escaped; this one is plain text.
  final String? title;
}

// Matches characters that render as emoji — either those with default emoji
// presentation, or text-default characters forced to emoji via VS16 (U+FE0F).
//
// Uses Unicode property escapes so new emoji are covered automatically when
// Dart's ICU tables update, with no hardcoded code-point ranges to maintain.
final _emojiRegex = RegExp(r'\p{Emoji_Presentation}|\p{Emoji}\uFE0F', unicode: true);

/// Renders markdown text with themed styling.
///
/// Web addresses in the text are links. An address written without a scheme,
/// such as `example.com` or `www.example.com`, opens over `https://`, and is a
/// link only when it ends in a known top-level domain.
///
/// {@tool snippet}
///
/// Basic markdown rendering:
///
/// ```dart
/// StreamMessageText('**Hello** _world_')
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// With custom code handling and mention support:
///
/// ```dart
/// StreamMessageText(
///   responseMarkdown,
///   syntaxHighlighter: mySyntaxHighlighter,
///   builders: {'pre': MyCodeBlockBuilder()},
///   onTapLink: (text, href, title) => launchUrl(Uri.parse(href ?? '')),
///   onTapMention: (displayText, id) => navigateToProfile(id),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamMessageTextStyle], for customizing text appearance.
///  * [StreamMessageItemTheme], for theming via the widget tree.
///  * [kStreamMentionScheme], the protocol prefix used for mention detection.
class StreamMessageText extends StatelessWidget {
  /// Creates a markdown message text widget.
  StreamMessageText(
    String text, {
    super.key,
    EdgeInsetsGeometry? padding,
    StreamMessageTextStyle? style,
    bool selectable = false,
    MarkdownTapLinkCallback? onTapLink,
    MarkdownTapMentionCallback? onTapMention,
    MarkdownTapAnyMentionCallback? onTapAnyMention,
    VoidCallback? onTapText,
    MarkdownImageBuilder? imageBuilder,
    StreamMarkdownImagePredicate? showImage,
    SyntaxHighlighter? syntaxHighlighter,
    Map<String, MarkdownElementBuilder>? builders,
    Map<String, MarkdownPaddingBuilder>? paddingBuilders,
    List<md.BlockSyntax>? blockSyntaxes,
    List<md.InlineSyntax>? inlineSyntaxes,
    md.ExtensionSet? extensionSet,
    bool softLineBreak = false,
    bool fitContent = true,
    MarkdownStyleSheet? styleSheet,
  }) : props = .new(
         text: text,
         padding: padding,
         style: style,
         selectable: selectable,
         onTapLink: onTapLink,
         onTapMention: onTapMention,
         onTapAnyMention: onTapAnyMention,
         onTapText: onTapText,
         imageBuilder: imageBuilder,
         showImage: showImage,
         syntaxHighlighter: syntaxHighlighter,
         builders: builders,
         paddingBuilders: paddingBuilders,
         blockSyntaxes: blockSyntaxes,
         inlineSyntaxes: inlineSyntaxes,
         extensionSet: extensionSet,
         softLineBreak: softLineBreak,
         fitContent: fitContent,
         styleSheet: styleSheet,
       );

  /// The properties that configure this widget.
  final StreamMessageTextProps props;

  @override
  Widget build(BuildContext context) {
    final builder = StreamComponentFactory.of(context).messageText;
    if (builder != null) return builder(context, props);
    return DefaultStreamMessageText(props: props);
  }

  /// Returns the number of emoji grapheme clusters if [text] contains only
  /// emojis (ignoring whitespace), or `null` if the text is empty or contains
  /// any non-emoji characters.
  ///
  /// Useful for determining jumbomoji rendering such as larger font sizes
  /// or hiding the message bubble.
  ///
  /// ```dart
  /// StreamMessageText.emojiCount('🚀')        // 1
  /// StreamMessageText.emojiCount('👍🔥')      // 2
  /// StreamMessageText.emojiCount('❤️🎉😍')    // 3
  /// StreamMessageText.emojiCount('🎉🎉🎉🎉')  // 4
  /// StreamMessageText.emojiCount('Hello 👋')   // null (mixed)
  /// StreamMessageText.emojiCount('👨‍👩‍👧')       // 1 (ZWJ family)
  /// StreamMessageText.emojiCount('🇺🇸')       // 1 (flag)
  /// StreamMessageText.emojiCount('👍🏽')       // 1 (skin tone)
  /// ```
  static int? emojiCount(String? text) {
    final trimmed = text?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final graphemes = trimmed.characters.where((c) => c.trim().isNotEmpty);

    for (final grapheme in graphemes) {
      if (!_emojiRegex.hasMatch(grapheme)) return null;
    }

    return graphemes.length;
  }
}

/// Properties for configuring a [StreamMessageText].
///
/// See also:
///
///  * [StreamMessageText], which uses these properties.
///  * [DefaultStreamMessageText], the default implementation.
@immutable
class StreamMessageTextProps {
  /// Creates properties for a markdown message text widget.
  const StreamMessageTextProps({
    required this.text,
    this.padding,
    this.style,
    this.selectable = false,
    this.onTapLink,
    this.onTapMention,
    this.onTapAnyMention,
    this.onTapText,
    this.imageBuilder,
    this.showImage,
    this.syntaxHighlighter,
    this.builders,
    this.paddingBuilders,
    this.blockSyntaxes,
    this.inlineSyntaxes,
    this.extensionSet,
    this.softLineBreak = false,
    this.fitContent = true,
    this.styleSheet,
  });

  /// The markdown text to render.
  final String text;

  /// Optional padding override for the text content.
  ///
  /// When non-null, takes precedence over the theme-resolved value.
  final EdgeInsetsGeometry? padding;

  /// Optional style overrides for placement-aware styling.
  ///
  /// Fields left null fall back to the inherited [StreamMessageItemTheme],
  /// then to built-in defaults.
  final StreamMessageTextStyle? style;

  /// Whether text is selectable.
  final bool selectable;

  /// Called when a link is tapped.
  final MarkdownTapLinkCallback? onTapLink;

  /// Called when a user-type mention is tapped.
  ///
  /// Mentions use the `[text](mention:id)` format. Only invoked for user
  /// mentions; to handle every mention kind in a single callback, prefer
  /// [onTapAnyMention] instead.
  ///
  /// When both callbacks are provided, [onTapAnyMention] takes precedence
  /// and this callback is not invoked.
  final MarkdownTapMentionCallback? onTapMention;

  /// Called when a mention of any kind is tapped.
  ///
  /// Receives the [StreamMentionType] decoded from the URL scheme along with the
  /// display text and the id payload. Takes precedence over
  /// [onTapMention] when both are set.
  final MarkdownTapAnyMentionCallback? onTapAnyMention;

  /// Called when non-link text is tapped.
  final VoidCallback? onTapText;

  /// Builds the markdown images that [showImage] allows.
  ///
  /// Defaults to a [StreamNetworkImage] of the image. A `#widthxheight` size hint in the image's address is ignored.
  final MarkdownImageBuilder? imageBuilder;

  /// Whether a markdown image is shown as an image rather than as a link.
  ///
  /// Images it rejects, every image when it is null, and images that are not `http` or `https` are shown as links
  /// labelled with their alt text, or else their host, and are not loaded. It is called while the text is built, so
  /// consider keeping it cheap and comparing [Uri.scheme] and [Uri.host] exactly.
  ///
  /// Text already shown may keep the result of the previous [showImage] until [text] changes; consider giving the
  /// widget a new [Key] to apply a new [showImage] at once.
  ///
  /// ```dart
  /// StreamMessageText(
  ///   text,
  ///   showImage: (image) => image.uri.scheme == 'https' && image.uri.host == 'cdn.example.com',
  /// )
  /// ```
  final StreamMarkdownImagePredicate? showImage;

  /// Syntax highlighter for code blocks.
  final SyntaxHighlighter? syntaxHighlighter;

  /// Custom element builders keyed by tag name.
  final Map<String, MarkdownElementBuilder>? builders;

  /// Custom padding builders keyed by tag name.
  final Map<String, MarkdownPaddingBuilder>? paddingBuilders;

  /// Additional block-level syntax parsers.
  final List<md.BlockSyntax>? blockSyntaxes;

  /// Additional inline-level syntax parsers.
  final List<md.InlineSyntax>? inlineSyntaxes;

  /// Markdown extension set.
  final md.ExtensionSet? extensionSet;

  /// Whether soft line breaks are treated as hard breaks.
  final bool softLineBreak;

  /// Whether the widget sizes to fit its content.
  final bool fitContent;

  /// Additional style sheet for customising headings, code blocks, tables,
  /// and other markdown styles not exposed in [StreamMessageTextStyle].
  final MarkdownStyleSheet? styleSheet;
}

/// The default implementation of [StreamMessageText].
///
/// See also:
///
///  * [StreamMessageText], the public API widget.
///  * [StreamMessageTextProps], which configures this widget.
class DefaultStreamMessageText extends StatelessWidget {
  /// Creates a default message text widget with the given [props].
  const DefaultStreamMessageText({super.key, required this.props});

  /// The properties that configure this widget.
  final StreamMessageTextProps props;

  @override
  Widget build(BuildContext context) {
    final layout = StreamMessageLayout.of(context);
    final themeStyle = StreamMessageItemTheme.of(context).text;
    final defaults = _StreamMessageTextDefaults(context);

    final resolve = StreamMessageLayoutResolver(layout, [props.style, themeStyle, defaults]);

    final effectivePadding = props.padding ?? resolve((s) => s?.padding);
    final effectiveTextColor = resolve((s) => s?.textColor);
    var effectiveTextStyle = resolve((s) => s?.textStyle).copyWith(color: effectiveTextColor);
    final effectiveLinkColor = resolve((s) => s?.linkColor);
    final effectiveLinkStyle = resolve((s) => s?.linkStyle).copyWith(color: effectiveLinkColor);

    final mentionStyles = _resolveMentionStyles(resolve);

    final contentType = layout.contentKind;
    final emojiCount = StreamMessageText.emojiCount(props.text);
    if (emojiCount case final count? when contentType == .jumbomoji) {
      final emojiStyle = switch (count) {
        1 => resolve((s) => s?.singleEmojiStyle),
        2 => resolve((s) => s?.doubleEmojiStyle),
        3 => resolve((s) => s?.tripleEmojiStyle),
        _ => null, // No emoji style (Fallback to regular style)
      };

      effectiveTextStyle = effectiveTextStyle.merge(emojiStyle);
    }

    final markdownSheet = _resolveMarkdownStyleSheet(
      theme: Theme.of(context),
      textStyle: effectiveTextStyle,
      linkStyle: effectiveLinkStyle,
    ).merge(props.styleSheet);

    // Prepend mention syntax so `[text](mention[-type]:id)` is intercepted
    // before the standard LinkSyntax, producing `mention` elements.
    // Regular `a` elements are never touched.
    final effectiveInlineSyntaxes = [
      _mentionSyntax,
      ...?props.inlineSyntaxes,
      _StreamImageSyntax(showImage: props.showImage),
      _linkSyntax,
    ];

    // Base mention style — variant-specific overrides from [mentionStyles]
    // are merged on top of this in [_StreamMentionBuilder].
    final baseMentionStyle = resolve((s) => s?.mentionStyle).copyWith(
      color: resolve((s) => s?.mentionColor),
      backgroundColor: resolve((s) => s?.mentionBackgroundColor),
    );

    final effectiveBuilders = {
      kStreamMentionScheme: _StreamMentionBuilder(
        stylesByType: mentionStyles,
        fallbackStyle: baseMentionStyle,
        onTap: props.onTapMention,
        onTapAny: props.onTapAnyMention,
      ),
      ...?props.builders,
    };

    return Padding(
      padding: effectivePadding,
      child: MarkdownBody(
        data: props.text,
        selectable: props.selectable,
        styleSheet: markdownSheet,
        styleSheetTheme: .platform,
        syntaxHighlighter: props.syntaxHighlighter,
        onTapLink: props.onTapLink,
        onTapText: props.onTapText,
        imageBuilder: props.imageBuilder ?? _buildImage,
        builders: effectiveBuilders,
        paddingBuilders: props.paddingBuilders ?? const {},
        blockSyntaxes: props.blockSyntaxes,
        inlineSyntaxes: effectiveInlineSyntaxes,
        extensionSet: props.extensionSet,
        softLineBreak: props.softLineBreak,
        fitContent: props.fitContent,
        // The default builds Flutter's own toolbar, which needs that library's
        // MaterialLocalizations rather than material_ui's.
        //
        // TODO(material-ui): drop once flutter_markdown_plus supports material_ui.
        // https://linear.app/stream/issue/flu-701
        contextMenuBuilder: _buildContextMenu,
      ),
    );
  }

  static Widget _buildContextMenu(BuildContext context, EditableTextState editableTextState) {
    return AdaptiveTextSelectionToolbar.editableText(editableTextState: editableTextState);
  }

  // Stateless, so shared instead of recompiling its pattern on every build.
  static final _mentionSyntax = _StreamMentionSyntax();
  static final _linkSyntax = _StreamLinkSyntax();

  static Widget _buildImage(Uri uri, String? title, String? alt) {
    return StreamNetworkImage(uri.toString(), semanticLabel: alt);
  }

  // Shared across messages because building a sheet is costly.
  // The caller's sheet is merged after the lookup, not keyed on, because
  // `MarkdownStyleSheet.==` ignores some fields.
  static final _styleSheetCache = Expando<Map<(TextStyle, TextStyle), MarkdownStyleSheet>>();

  // Each jumbomoji size and alignment-specific text style adds an entry.
  static const _maxStyleSheetsPerTheme = 32;

  static MarkdownStyleSheet _resolveMarkdownStyleSheet({
    required ThemeData theme,
    required TextStyle textStyle,
    required TextStyle linkStyle,
  }) {
    final cache = _styleSheetCache[theme] ??= {};
    final key = (textStyle, linkStyle);
    if (cache[key] case final cached?) return cached;

    final legacyTheme = _toLegacyTheme(theme);
    final streamThemeData = legacyTheme.copyWith(
      textTheme: legacyTheme.textTheme.apply(
        bodyColor: textStyle.color,
        decoration: textStyle.decoration,
        decorationColor: textStyle.decorationColor,
        decorationStyle: textStyle.decorationStyle,
        fontFamily: textStyle.fontFamily,
        fontFamilyFallback: textStyle.fontFamilyFallback,
      ),
    );

    final sheet = MarkdownStyleSheet.fromTheme(
      streamThemeData,
    ).copyWith(p: textStyle, a: linkStyle);

    if (cache.length >= _maxStyleSheetsPerTheme) cache.remove(cache.keys.first);
    return cache[key] = sheet;
  }

  // Restates [theme] in Flutter's own Material library for
  // [MarkdownStyleSheet.fromTheme], which still takes that ThemeData. Maps
  // the fields fromTheme reads.
  //
  // TODO(material-ui): drop once flutter_markdown_plus supports material_ui.
  // https://linear.app/stream/issue/flu-701
  static legacy.ThemeData _toLegacyTheme(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return legacy.ThemeData(
      colorScheme: legacy.ColorScheme(
        brightness: colorScheme.brightness,
        primary: colorScheme.primary,
        onPrimary: colorScheme.onPrimary,
        secondary: colorScheme.secondary,
        onSecondary: colorScheme.onSecondary,
        error: colorScheme.error,
        onError: colorScheme.onError,
        surface: colorScheme.surface,
        onSurface: colorScheme.onSurface,
        surfaceContainerHighest: colorScheme.surfaceContainerHighest,
      ),
      primaryColor: theme.primaryColor,
      cardColor: theme.cardColor,
      dividerColor: theme.dividerColor,
      cardTheme: legacy.CardThemeData(color: theme.cardTheme.color),
      textTheme: legacy.TextTheme(
        displayMedium: textTheme.displayMedium,
        displaySmall: textTheme.displaySmall,
        headlineMedium: textTheme.headlineMedium,
        headlineSmall: textTheme.headlineSmall,
        titleLarge: textTheme.titleLarge,
        titleMedium: textTheme.titleMedium,
        bodyLarge: textTheme.bodyLarge,
        bodyMedium: textTheme.bodyMedium,
      ),
    );
  }

  // Resolves one text style per mention kind. Each variant-specific lookup
  // falls back to the corresponding base property — [mentionStyle],
  // [mentionColor], [mentionBackgroundColor] — so the entry is always
  // fully populated.
  Map<StreamMentionType, TextStyle> _resolveMentionStyles(
    StreamMessageLayoutResolver<StreamMessageTextStyle> resolve,
  ) {
    TextStyle styleFor(StreamMentionType type) {
      // Per the chat design system, `@channel` and `@here` share the
      // `mention-broadcast` styling.
      final variantStyle =
          switch (type) {
            .channel || .here => resolve.maybeResolve((s) => s?.mentionBroadcastStyle),
            .role => resolve.maybeResolve((s) => s?.mentionRoleStyle),
            .group => resolve.maybeResolve((s) => s?.mentionGroupStyle),
            .user => resolve.maybeResolve((s) => s?.mentionUserStyle),
            _ => null,
          } ??
          resolve((s) => s?.mentionStyle);

      final variantColor =
          switch (type) {
            .channel || .here => resolve.maybeResolve((s) => s?.mentionBroadcastColor),
            .role => resolve.maybeResolve((s) => s?.mentionRoleColor),
            .group => resolve.maybeResolve((s) => s?.mentionGroupColor),
            .user => resolve.maybeResolve((s) => s?.mentionUserColor),
            _ => null,
          } ??
          resolve((s) => s?.mentionColor);

      final variantBg =
          switch (type) {
            .channel || .here => resolve.maybeResolve((s) => s?.mentionBroadcastBackgroundColor),
            .role => resolve.maybeResolve((s) => s?.mentionRoleBackgroundColor),
            .group => resolve.maybeResolve((s) => s?.mentionGroupBackgroundColor),
            .user => resolve.maybeResolve((s) => s?.mentionUserBackgroundColor),
            _ => null,
          } ??
          resolve((s) => s?.mentionBackgroundColor);

      return variantStyle.copyWith(
        color: variantColor,
        backgroundColor: variantBg,
      );
    }

    return {
      for (final type in const [
        StreamMentionType.channel,
        StreamMentionType.here,
        StreamMentionType.role,
        StreamMentionType.group,
        StreamMentionType.user,
      ])
        type: styleFor(type),
    };
  }
}

// Intercepts `[text](mention[-type]:id)` patterns before the standard link
// parser, emitting a `mention` element instead of a regular link.
//
// Given `[@Alice](mention:user123)` or `[@admin](mention-role:admin)`:
//
//  * Emits a `mention` element with text content `@Alice` / `@admin`.
//  * Stores the URL-decoded id (`user123` / `admin`) in the `id` attribute.
//  * Stores the captured type (`user` / `channel` / `here` / `role` / `group`)
//    in the `type` attribute. Bare `mention:` (no suffix) resolves to `user`.
//  * Regular links are never touched.
class _StreamMentionSyntax extends md.InlineSyntax {
  _StreamMentionSyntax({
    String scheme = kStreamMentionScheme,
  }) : super(
         '\\[([^\\]\\n]+)\\]\\(${RegExp.escape(scheme)}(?:-(user|channel|here|role|group))?:([^)\\s]+)\\)',
       );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final displayText = match.group(1)!;
    final type = match.group(2) ?? StreamMentionType.user;
    final rawId = match.group(3)!;

    final el = md.Element.text('mention', displayText);
    el.attributes['id'] = _decodeId(rawId);
    el.attributes['type'] = type;
    parser.addNode(el);
    return true;
  }

  static final _malformedEscape = RegExp('%(?![0-9A-Fa-f]{2})');

  // The percent-decoded [rawId], or [rawId] itself if it isn't valid
  // percent-encoded UTF-8.
  static String _decodeId(String rawId) {
    if (rawId.contains(_malformedEscape)) return rawId;
    try {
      return Uri.decodeComponent(rawId);
    } on FormatException {
      return rawId;
    }
  }
}

// Links the web addresses found by [findLinkAt], with or without a scheme,
// and keeps an address in the label of a link as part of that link, as in
// `[example.com](https://example.com/docs)`.
//
// Other links, such as email addresses, are left to the markdown autolinks.
class _StreamLinkSyntax extends md.LinkSyntax {
  @override
  bool tryMatch(md.InlineParser parser, [int? startMatchPos]) {
    if (super.tryMatch(parser, startMatchPos)) return true;

    final start = startMatchPos ?? parser.pos;
    final link = findLinkAt(parser.source, start);
    if (link == null) return false;

    final anchor = md.Element.text('a', link.text);
    anchor.attributes['href'] = link.url;

    parser
      ..writeText()
      ..addNode(anchor)
      ..consume(link.end - start);
    return true;
  }

  @override
  md.Node createNode(
    String destination,
    String? title, {
    required List<md.Node> Function() getChildren,
  }) {
    return super.createNode(
      destination,
      title,
      getChildren: () => _withoutLinks(getChildren()),
    );
  }

  // The [nodes] with every link in them replaced by its children.
  static List<md.Node> _withoutLinks(List<md.Node> nodes) {
    return [
      for (final node in nodes)
        if (node is md.Element && node.tag == 'a')
          ..._withoutLinks(node.children ?? const [])
        else if (node is md.Element && node.children != null)
          _withoutLinksIn(node)
        else
          node,
    ];
  }

  // A copy of [element] with every link in its children replaced by its own
  // children.
  static md.Element _withoutLinksIn(md.Element element) {
    final children = _withoutLinks(element.children!);
    return md.Element(element.tag, children)..attributes.addAll(element.attributes);
  }
}

// Parses markdown images as images only when [showImage] allows them, and as
// links to the image otherwise.
class _StreamImageSyntax extends md.ImageSyntax {
  factory _StreamImageSyntax({StreamMarkdownImagePredicate? showImage}) {
    return showImage == null ? _shared : _StreamImageSyntax._(showImage);
  }

  _StreamImageSyntax._(this.showImage);

  static final _shared = _StreamImageSyntax._(null);

  final StreamMarkdownImagePredicate? showImage;

  static const _maxLabelLength = 48;

  static String _unescapeHtml(String text) {
    return text.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&amp;', '&');
  }

  @override
  md.Element createNode(
    String destination,
    String? title, {
    required List<md.Node> Function() getChildren,
  }) {
    final image = super.createNode(destination, title, getChildren: getChildren);
    final src = image.attributes['src']!;
    final alt = image.attributes['alt'] ?? '';
    final imageTitle = image.attributes['title'];
    final uri = Uri.tryParse(src);

    if (uri != null && (uri.isScheme('http') || uri.isScheme('https'))) {
      final markdownImage = StreamMarkdownImage(
        uri: uri.removeFragment(),
        alt: alt,
        title: imageTitle == null ? null : _unescapeHtml(imageTitle),
      );
      if (showImage?.call(markdownImage) ?? false) return image;
    }

    var label = alt;
    if (label.isEmpty) {
      final host = uri?.host ?? '';
      final address = host.isNotEmpty ? host : src;
      label = address.length > _maxLabelLength ? '${address.substring(0, _maxLabelLength - 1)}…' : address;
    }

    return md.Element.text('a', label)
      ..attributes['href'] = src
      ..attributes.addAll({'title': ?imageTitle});
  }
}

// Renders `mention` elements as tappable styled text with pointer cursor.
//
// Per-element style resolution: reads the `type` attribute set by
// [_StreamMentionSyntax] and merges any variant-specific overrides from
// [stylesByType] on top of [fallbackStyle], which carries the base mention
// style. Variants without overrides fall through to [fallbackStyle] alone.
//
// Tap dispatch: [onTapAny] takes precedence and receives the [MentionType].
// When [onTapAny] is null, the legacy [onTap] fires only for user mentions so
// existing customer code never sees a non-user payload.
class _StreamMentionBuilder extends MarkdownElementBuilder {
  _StreamMentionBuilder({
    required this.stylesByType,
    required this.fallbackStyle,
    this.onTap,
    this.onTapAny,
  });

  final Map<StreamMentionType, TextStyle> stylesByType;
  final TextStyle fallbackStyle;
  final MarkdownTapMentionCallback? onTap;
  final MarkdownTapAnyMentionCallback? onTapAny;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final displayText = element.textContent;
    final id = element.attributes['id'] ?? '';
    final type = StreamMentionType(
      element.attributes['type'] ?? StreamMentionType.user,
    );
    final style = fallbackStyle.merge(stylesByType[type]);

    final VoidCallback? handleTap;
    if (onTapAny case final onTapAny?) {
      handleTap = () => onTapAny(displayText, type, id);
    } else if (onTap case final onTap? when type == StreamMentionType.user) {
      handleTap = () => onTap(displayText, id);
    } else {
      handleTap = null;
    }

    return MouseRegion(
      cursor: handleTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: handleTap,
        child: Text(displayText, style: preferredStyle?.merge(style) ?? style),
      ),
    );
  }
}

// Default values for [StreamMessageTextStyle] backed by stream design tokens.
class _StreamMessageTextDefaults extends StreamMessageTextStyle {
  _StreamMessageTextDefaults(this._context);

  final BuildContext _context;

  late final StreamColorScheme _colorScheme = _context.streamColorScheme;
  late final StreamTextTheme _textTheme = _context.streamTextTheme;

  @override
  StreamMessageLayoutProperty<EdgeInsetsGeometry> get padding => .resolveWith(
    (layout) => switch (layout.contentKind) {
      .jumbomoji => EdgeInsets.zero,
      _ => .symmetric(horizontal: _context.streamSpacing.sm),
    },
  );

  @override
  StreamMessageLayoutProperty<TextStyle> get textStyle => .all(_textTheme.bodyDefault);

  @override
  StreamMessageLayoutProperty<Color> get textColor => .resolveWith(
    (layout) => switch (layout.alignment) {
      .start => _colorScheme.textPrimary,
      .end => _colorScheme.brand.shade900,
    },
  );

  @override
  StreamMessageLayoutProperty<TextStyle> get linkStyle => .all(_textTheme.bodyLink);

  @override
  StreamMessageLayoutProperty<Color> get linkColor => .all(_colorScheme.textLink);

  @override
  StreamMessageLayoutProperty<TextStyle> get mentionStyle => .all(_textTheme.bodyLink);

  @override
  StreamMessageLayoutProperty<Color> get mentionColor => .all(_colorScheme.textLink);

  @override
  StreamMessageLayoutProperty<Color> get mentionBackgroundColor => .all(StreamColors.transparent);

  @override
  StreamMessageLayoutProperty<TextStyle> get singleEmojiStyle {
    return .all(.new(fontSize: StreamEmojiSize.xxl.value, height: 1));
  }

  @override
  StreamMessageLayoutProperty<TextStyle> get doubleEmojiStyle {
    return .all(.new(fontSize: StreamEmojiSize.xl.value, height: 1));
  }

  @override
  StreamMessageLayoutProperty<TextStyle> get tripleEmojiStyle {
    return .all(.new(fontSize: StreamEmojiSize.lg.value, height: 1));
  }
}
