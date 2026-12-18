import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import 'components/stream_adaptive_menu_anchor_theme.dart';
import 'components/stream_app_bar_theme.dart';
import 'components/stream_audio_waveform_theme.dart';
import 'components/stream_avatar_theme.dart';
import 'components/stream_badge_count_theme.dart';
import 'components/stream_badge_notification_theme.dart';
import 'components/stream_banner_theme.dart';
import 'components/stream_bottom_app_bar_theme.dart';
import 'components/stream_bottom_nav_bar_theme.dart';
import 'components/stream_button_theme.dart';
import 'components/stream_checkbox_theme.dart';
import 'components/stream_command_chip_theme.dart';
import 'components/stream_context_menu_action_theme.dart';
import 'components/stream_context_menu_anchor_theme.dart';
import 'components/stream_context_menu_heading_theme.dart';
import 'components/stream_context_menu_theme.dart';
import 'components/stream_emoji_button_theme.dart';
import 'components/stream_emoji_chip_theme.dart';
import 'components/stream_empty_state_theme.dart';
import 'components/stream_error_badge_theme.dart';
import 'components/stream_inline_link_theme.dart';
import 'components/stream_inline_notification_theme.dart';
import 'components/stream_jump_to_unread_button_theme.dart';
import 'components/stream_list_section_header_theme.dart';
import 'components/stream_list_tile_theme.dart';
import 'components/stream_media_viewer_theme.dart';
import 'components/stream_message_composer_attachment_theme.dart';
import 'components/stream_message_composer_edit_message_attachment_theme.dart';
import 'components/stream_message_composer_file_attachment_theme.dart';
import 'components/stream_message_composer_link_preview_attachment_theme.dart';
import 'components/stream_message_composer_media_attachment_theme.dart';
import 'components/stream_message_composer_reply_attachment_theme.dart';
import 'components/stream_message_composer_unsupported_attachment_theme.dart';
import 'components/stream_message_item_theme.dart';
import 'components/stream_modal_dialog_theme.dart';
import 'components/stream_modal_header_theme.dart';
import 'components/stream_modal_window_theme.dart';
import 'components/stream_online_indicator_theme.dart';
import 'components/stream_playback_speed_toggle_theme.dart';
import 'components/stream_progress_bar_theme.dart';
import 'components/stream_radio_button_theme.dart';
import 'components/stream_reaction_picker_theme.dart';
import 'components/stream_reactions_theme.dart';
import 'components/stream_search_input_theme.dart';
import 'components/stream_select_input_theme.dart';
import 'components/stream_sheet_header_theme.dart';
import 'components/stream_sheet_theme.dart';
import 'components/stream_skeleton_loading_theme.dart';
import 'components/stream_snackbar_theme.dart';
import 'components/stream_split_button_theme.dart';
import 'components/stream_stepper_theme.dart';
import 'components/stream_switch_theme.dart';
import 'components/stream_tab_bar_theme.dart';
import 'components/stream_text_input_theme.dart';
import 'components/stream_typing_indicator_dots_theme.dart';
import 'primitives/stream_elevation.dart';
import 'primitives/stream_icons.dart';
import 'primitives/stream_radius.dart';
import 'primitives/stream_spacing.dart';
import 'primitives/stream_typography.dart';
import 'semantics/stream_box_shadow.dart';
import 'semantics/stream_color_scheme.dart';
import 'semantics/stream_text_theme.dart';
import 'stream_surface_style.dart';

part 'stream_theme.g.theme.dart';

/// The main theme configuration for Stream design system.
///
/// [StreamTheme] aggregates all design tokens and component themes into a
/// single theme object. It supports light, dark, and high contrast modes
/// with platform-aware defaults.
///
/// {@tool snippet}
///
/// Create a light theme:
///
/// ```dart
/// final theme = StreamTheme.light();
/// final primaryColor = theme.colorScheme.brand.shade500;
/// final spacing = theme.spacing.md;
/// ```
/// {@end-tool}
/// {@tool snippet}
///
/// Create a theme based on brightness:
///
/// ```dart
/// final theme = StreamTheme(brightness: Brightness.dark);
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamColorScheme], which defines semantic colors.
///  * [StreamTypography], which defines typography primitives.
///  * [StreamTextTheme], which defines semantic text styles.
///  * [StreamRadius], which defines border radius values.
///  * [StreamSpacing], which defines spacing values.
///  * [StreamElevation], which defines Material elevation levels.
///  * [StreamBoxShadow], which defines elevation shadows.
///  * [StreamButtonThemeData], which defines button styles.
///  * [StreamAvatarThemeData], which defines avatar styles.
@immutable
@ThemeExtensions(constructor: 'raw', buildContextExtension: false)
class StreamTheme extends ThemeExtension<StreamTheme> with _$StreamTheme {
  /// Creates a theme configuration.
  ///
  /// The theme is configured based on the given [brightness]. If [brightness]
  /// is not provided, it defaults to [Brightness.light].
  ///
  /// The [platform] parameter affects platform-specific defaults for
  /// typography and radius. If not provided, it defaults to
  /// [defaultTargetPlatform].
  ///
  /// If [typography] is provided, it will be used to build [textTheme].
  ///
  /// [fontFamily] and [fontFamilyFallback] are applied to the default
  /// [textTheme], as [ThemeData.fontFamily] is to Material's. They have no
  /// effect when [textTheme] is provided. Without them, [StreamTheme.of]
  /// takes the family of the ambient [ThemeData.textTheme].
  ///
  /// A single family suits fonts that hold every weight in one family. For
  /// fonts registered as one family per weight, such as `google_fonts`, pass
  /// a [textTheme] built by the font package instead, or the heavier styles
  /// are drawn with synthesized bold.
  ///
  /// See also:
  ///
  ///  * [StreamTheme.light], which creates a light theme.
  ///  * [StreamTheme.dark], which creates a dark theme.
  factory StreamTheme({
    Brightness? brightness,
    TargetPlatform? platform,
    StreamSurfaceStyle? surfaceStyle,
    StreamElevation? elevation,
    StreamIcons? icons,
    StreamRadius? radius,
    StreamSpacing? spacing,
    StreamTypography? typography,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    StreamColorScheme? colorScheme,
    StreamTextTheme? textTheme,
    StreamBoxShadow? boxShadow,
    // Components themes
    StreamAdaptiveMenuAnchorThemeData? adaptiveMenuAnchorTheme,
    StreamAppBarThemeData? appBarTheme,
    StreamAudioWaveformThemeData? audioWaveformTheme,
    StreamAvatarThemeData? avatarTheme,
    StreamBadgeCountThemeData? badgeCountTheme,
    StreamBadgeNotificationThemeData? badgeNotificationTheme,
    StreamBannerThemeData? bannerTheme,
    StreamBottomAppBarThemeData? bottomAppBarTheme,
    StreamBottomNavBarThemeData? bottomNavBarTheme,
    StreamButtonThemeData? buttonTheme,
    StreamCheckboxThemeData? checkboxTheme,
    StreamCommandChipThemeData? commandChipTheme,
    StreamContextMenuThemeData? contextMenuTheme,
    StreamContextMenuActionThemeData? contextMenuActionTheme,
    StreamContextMenuAnchorThemeData? contextMenuAnchorTheme,
    StreamContextMenuHeadingThemeData? contextMenuHeadingTheme,
    StreamEmojiButtonThemeData? emojiButtonTheme,
    StreamEmojiChipThemeData? emojiChipTheme,
    StreamEmptyStateThemeData? emptyStateTheme,
    StreamErrorBadgeThemeData? errorBadgeTheme,
    StreamInlineLinkThemeData? inlineLinkTheme,
    StreamInlineNotificationThemeData? inlineNotificationTheme,
    StreamJumpToUnreadButtonThemeData? jumpToUnreadButtonTheme,
    StreamListSectionHeaderThemeData? listSectionHeaderTheme,
    StreamListTileThemeData? listTileTheme,
    StreamMediaViewerThemeData? mediaViewerTheme,
    StreamMessageComposerAttachmentThemeData? messageComposerAttachmentTheme,
    StreamMessageComposerEditMessageAttachmentThemeData? messageComposerEditMessageAttachmentTheme,
    StreamMessageComposerFileAttachmentThemeData? messageComposerFileAttachmentTheme,
    StreamMessageComposerLinkPreviewAttachmentThemeData? messageComposerLinkPreviewAttachmentTheme,
    StreamMessageComposerMediaAttachmentThemeData? messageComposerMediaAttachmentTheme,
    StreamMessageComposerReplyAttachmentThemeData? messageComposerReplyAttachmentTheme,
    StreamMessageComposerUnsupportedAttachmentThemeData? messageComposerUnsupportedAttachmentTheme,
    StreamMessageItemThemeData? messageItemTheme,
    StreamModalDialogThemeData? modalDialogTheme,
    StreamModalHeaderThemeData? modalHeaderTheme,
    StreamModalWindowThemeData? modalWindowTheme,
    StreamTextInputThemeData? textInputTheme,
    StreamOnlineIndicatorThemeData? onlineIndicatorTheme,
    StreamPlaybackSpeedToggleThemeData? playbackSpeedToggleTheme,
    StreamProgressBarThemeData? progressBarTheme,
    StreamRadioButtonThemeData? radioButtonTheme,
    StreamReactionPickerThemeData? reactionPickerTheme,
    StreamReactionsThemeData? reactionsTheme,
    StreamSearchInputThemeData? searchInputTheme,
    StreamSelectInputThemeData? selectInputTheme,
    StreamSheetHeaderThemeData? sheetHeaderTheme,
    StreamSheetThemeData? sheetTheme,
    StreamSkeletonLoadingThemeData? skeletonLoadingTheme,
    StreamSnackbarThemeData? snackbarTheme,
    StreamSplitButtonThemeData? splitButtonTheme,
    StreamStepperThemeData? stepperTheme,
    StreamSwitchThemeData? switchTheme,
    StreamTabBarThemeData? tabBarTheme,
    StreamTypingIndicatorDotsThemeData? typingIndicatorDotsTheme,
  }) {
    assert(
      colorScheme == null || brightness == null || colorScheme.brightness == brightness,
      'colorScheme brightness must match theme brightness if provided',
    );

    platform ??= defaultTargetPlatform;
    final effectiveBrightness = brightness ?? colorScheme?.brightness ?? .light;
    final isDark = effectiveBrightness == Brightness.dark;

    // Primitives
    elevation ??= const StreamElevation();
    icons ??= const StreamIcons();
    radius ??= const StreamRadius();
    spacing ??= const StreamSpacing();
    typography ??= StreamTypography(platform: platform);

    // Semantics
    colorScheme ??= isDark ? StreamColorScheme.dark() : StreamColorScheme.light();
    textTheme ??= StreamTextTheme(typography: typography).apply(
      color: colorScheme.systemText,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
    );
    boxShadow ??= isDark ? StreamBoxShadow.dark() : StreamBoxShadow.light();

    // Components
    surfaceStyle ??= StreamSurfaceStyle.regular;
    adaptiveMenuAnchorTheme ??= const StreamAdaptiveMenuAnchorThemeData();
    appBarTheme ??= const StreamAppBarThemeData();
    audioWaveformTheme ??= const StreamAudioWaveformThemeData();
    avatarTheme ??= const StreamAvatarThemeData();
    badgeCountTheme ??= const StreamBadgeCountThemeData();
    badgeNotificationTheme ??= const StreamBadgeNotificationThemeData();
    bannerTheme ??= const StreamBannerThemeData();
    bottomAppBarTheme ??= const StreamBottomAppBarThemeData();
    bottomNavBarTheme ??= const StreamBottomNavBarThemeData();
    buttonTheme ??= const StreamButtonThemeData();
    checkboxTheme ??= const StreamCheckboxThemeData();
    commandChipTheme ??= const StreamCommandChipThemeData();
    contextMenuTheme ??= const StreamContextMenuThemeData();
    contextMenuActionTheme ??= const StreamContextMenuActionThemeData();
    contextMenuAnchorTheme ??= const StreamContextMenuAnchorThemeData();
    contextMenuHeadingTheme ??= const StreamContextMenuHeadingThemeData();
    emojiButtonTheme ??= const StreamEmojiButtonThemeData();
    emojiChipTheme ??= const StreamEmojiChipThemeData();
    emptyStateTheme ??= const StreamEmptyStateThemeData();
    errorBadgeTheme ??= const StreamErrorBadgeThemeData();
    inlineLinkTheme ??= const StreamInlineLinkThemeData();
    inlineNotificationTheme ??= const StreamInlineNotificationThemeData();
    jumpToUnreadButtonTheme ??= const StreamJumpToUnreadButtonThemeData();
    listSectionHeaderTheme ??= const StreamListSectionHeaderThemeData();
    listTileTheme ??= const StreamListTileThemeData();
    mediaViewerTheme ??= const StreamMediaViewerThemeData();
    messageComposerAttachmentTheme ??= const StreamMessageComposerAttachmentThemeData();
    messageComposerEditMessageAttachmentTheme ??= const StreamMessageComposerEditMessageAttachmentThemeData();
    messageComposerFileAttachmentTheme ??= const StreamMessageComposerFileAttachmentThemeData();
    messageComposerLinkPreviewAttachmentTheme ??= const StreamMessageComposerLinkPreviewAttachmentThemeData();
    messageComposerMediaAttachmentTheme ??= const StreamMessageComposerMediaAttachmentThemeData();
    messageComposerReplyAttachmentTheme ??= const StreamMessageComposerReplyAttachmentThemeData();
    messageComposerUnsupportedAttachmentTheme ??= const StreamMessageComposerUnsupportedAttachmentThemeData();
    messageItemTheme ??= const StreamMessageItemThemeData();
    modalDialogTheme ??= const StreamModalDialogThemeData();
    modalHeaderTheme ??= const StreamModalHeaderThemeData();
    modalWindowTheme ??= const StreamModalWindowThemeData();
    textInputTheme ??= const StreamTextInputThemeData();
    onlineIndicatorTheme ??= const StreamOnlineIndicatorThemeData();
    playbackSpeedToggleTheme ??= const StreamPlaybackSpeedToggleThemeData();
    progressBarTheme ??= const StreamProgressBarThemeData();
    radioButtonTheme ??= const StreamRadioButtonThemeData();
    reactionPickerTheme ??= const StreamReactionPickerThemeData();
    reactionsTheme ??= const StreamReactionsThemeData();
    searchInputTheme ??= const StreamSearchInputThemeData();
    selectInputTheme ??= const StreamSelectInputThemeData();
    sheetHeaderTheme ??= const StreamSheetHeaderThemeData();
    sheetTheme ??= const StreamSheetThemeData();
    skeletonLoadingTheme ??= const StreamSkeletonLoadingThemeData();
    snackbarTheme ??= const StreamSnackbarThemeData();
    splitButtonTheme ??= const StreamSplitButtonThemeData();
    stepperTheme ??= const StreamStepperThemeData();
    switchTheme ??= const StreamSwitchThemeData();
    tabBarTheme ??= const StreamTabBarThemeData();
    typingIndicatorDotsTheme ??= const StreamTypingIndicatorDotsThemeData();

    return .raw(
      brightness: effectiveBrightness,
      surfaceStyle: surfaceStyle,
      elevation: elevation,
      icons: icons,
      radius: radius,
      spacing: spacing,
      typography: typography,
      colorScheme: colorScheme,
      textTheme: textTheme,
      boxShadow: boxShadow,
      adaptiveMenuAnchorTheme: adaptiveMenuAnchorTheme,
      appBarTheme: appBarTheme,
      audioWaveformTheme: audioWaveformTheme,
      avatarTheme: avatarTheme,
      badgeCountTheme: badgeCountTheme,
      badgeNotificationTheme: badgeNotificationTheme,
      bannerTheme: bannerTheme,
      bottomAppBarTheme: bottomAppBarTheme,
      bottomNavBarTheme: bottomNavBarTheme,
      buttonTheme: buttonTheme,
      checkboxTheme: checkboxTheme,
      commandChipTheme: commandChipTheme,
      contextMenuTheme: contextMenuTheme,
      contextMenuActionTheme: contextMenuActionTheme,
      contextMenuAnchorTheme: contextMenuAnchorTheme,
      contextMenuHeadingTheme: contextMenuHeadingTheme,
      emojiButtonTheme: emojiButtonTheme,
      emojiChipTheme: emojiChipTheme,
      emptyStateTheme: emptyStateTheme,
      errorBadgeTheme: errorBadgeTheme,
      inlineLinkTheme: inlineLinkTheme,
      inlineNotificationTheme: inlineNotificationTheme,
      jumpToUnreadButtonTheme: jumpToUnreadButtonTheme,
      listSectionHeaderTheme: listSectionHeaderTheme,
      listTileTheme: listTileTheme,
      mediaViewerTheme: mediaViewerTheme,
      messageComposerAttachmentTheme: messageComposerAttachmentTheme,
      messageComposerEditMessageAttachmentTheme: messageComposerEditMessageAttachmentTheme,
      messageComposerFileAttachmentTheme: messageComposerFileAttachmentTheme,
      messageComposerLinkPreviewAttachmentTheme: messageComposerLinkPreviewAttachmentTheme,
      messageComposerMediaAttachmentTheme: messageComposerMediaAttachmentTheme,
      messageComposerReplyAttachmentTheme: messageComposerReplyAttachmentTheme,
      messageComposerUnsupportedAttachmentTheme: messageComposerUnsupportedAttachmentTheme,
      messageItemTheme: messageItemTheme,
      modalDialogTheme: modalDialogTheme,
      modalHeaderTheme: modalHeaderTheme,
      modalWindowTheme: modalWindowTheme,
      textInputTheme: textInputTheme,
      onlineIndicatorTheme: onlineIndicatorTheme,
      playbackSpeedToggleTheme: playbackSpeedToggleTheme,
      progressBarTheme: progressBarTheme,
      radioButtonTheme: radioButtonTheme,
      reactionPickerTheme: reactionPickerTheme,
      reactionsTheme: reactionsTheme,
      searchInputTheme: searchInputTheme,
      selectInputTheme: selectInputTheme,
      sheetHeaderTheme: sheetHeaderTheme,
      sheetTheme: sheetTheme,
      skeletonLoadingTheme: skeletonLoadingTheme,
      snackbarTheme: snackbarTheme,
      splitButtonTheme: splitButtonTheme,
      stepperTheme: stepperTheme,
      switchTheme: switchTheme,
      tabBarTheme: tabBarTheme,
      typingIndicatorDotsTheme: typingIndicatorDotsTheme,
    );
  }

  /// Creates a light theme configuration.
  ///
  /// This is a convenience factory that calls [StreamTheme] with
  /// [Brightness.light].
  factory StreamTheme.light() => StreamTheme(brightness: .light);

  /// Creates a dark theme configuration.
  ///
  /// This is a convenience factory that calls [StreamTheme] with
  /// [Brightness.dark].
  factory StreamTheme.dark() => StreamTheme(brightness: .dark);

  const StreamTheme.raw({
    @Deprecated('Use colorScheme.brightness instead') this.brightness = Brightness.light,
    required this.surfaceStyle,
    required this.elevation,
    required this.icons,
    required this.radius,
    required this.spacing,
    required this.typography,
    required this.colorScheme,
    required this.textTheme,
    required this.boxShadow,
    required this.adaptiveMenuAnchorTheme,
    required this.appBarTheme,
    required this.audioWaveformTheme,
    required this.avatarTheme,
    required this.badgeCountTheme,
    required this.badgeNotificationTheme,
    required this.bannerTheme,
    required this.bottomAppBarTheme,
    required this.bottomNavBarTheme,
    required this.buttonTheme,
    required this.checkboxTheme,
    required this.commandChipTheme,
    required this.contextMenuTheme,
    required this.contextMenuActionTheme,
    required this.contextMenuAnchorTheme,
    required this.contextMenuHeadingTheme,
    required this.emojiButtonTheme,
    required this.emojiChipTheme,
    required this.emptyStateTheme,
    required this.errorBadgeTheme,
    required this.inlineLinkTheme,
    required this.inlineNotificationTheme,
    required this.jumpToUnreadButtonTheme,
    required this.listSectionHeaderTheme,
    required this.listTileTheme,
    required this.mediaViewerTheme,
    required this.messageComposerAttachmentTheme,
    required this.messageComposerEditMessageAttachmentTheme,
    required this.messageComposerFileAttachmentTheme,
    required this.messageComposerLinkPreviewAttachmentTheme,
    required this.messageComposerMediaAttachmentTheme,
    required this.messageComposerReplyAttachmentTheme,
    required this.messageComposerUnsupportedAttachmentTheme,
    required this.messageItemTheme,
    required this.modalDialogTheme,
    required this.modalHeaderTheme,
    required this.modalWindowTheme,
    required this.textInputTheme,
    required this.onlineIndicatorTheme,
    required this.playbackSpeedToggleTheme,
    required this.progressBarTheme,
    required this.radioButtonTheme,
    required this.reactionPickerTheme,
    required this.reactionsTheme,
    required this.searchInputTheme,
    required this.selectInputTheme,
    required this.sheetHeaderTheme,
    required this.sheetTheme,
    required this.skeletonLoadingTheme,
    required this.snackbarTheme,
    required this.splitButtonTheme,
    required this.stepperTheme,
    required this.switchTheme,
    required this.tabBarTheme,
    required this.typingIndicatorDotsTheme,
  });

  /// Returns the [StreamTheme] from the closest [Theme] ancestor.
  ///
  /// If no [StreamTheme] is found in the widget tree, a default theme is
  /// returned based on the current [Theme]'s brightness (light or dark).
  ///
  /// When the theme's [textTheme] sets no font family, the returned theme
  /// takes the family of the ambient [ThemeData.textTheme], so an app that
  /// sets only [ThemeData.fontFamily] gets its font in Stream text too.
  ///
  /// {@tool snippet}
  ///
  /// Access the theme in a widget:
  ///
  /// ```dart
  /// @override
  /// Widget build(BuildContext context) {
  ///   final theme = StreamTheme.of(context);
  ///   return Container(
  ///     color: theme.colorScheme.backgroundPrimary,
  ///     padding: EdgeInsets.all(theme.spacing.md),
  ///     child: Text('Hello', style: theme.textTheme.bodyDefault),
  ///   );
  /// }
  /// ```
  /// {@end-tool}
  static StreamTheme of(BuildContext context) {
    final theme = Theme.of(context);
    final materialStyle = theme.textTheme.bodyMedium;
    final streamTheme = theme.extension<StreamTheme>();
    if (streamTheme == null) {
      return StreamTheme(
        brightness: theme.brightness,
        fontFamily: materialStyle?.fontFamily,
        fontFamilyFallback: materialStyle?.fontFamilyFallback,
      );
    }

    return streamTheme._withAmbientFontFamily(materialStyle);
  }

  // Components replace the ambient text style with a StreamTextTheme style
  // rather than merging into it, so a style without a family drops the app's
  // font. Material avoids this by baking ThemeData.fontFamily into its text
  // theme; this does the same at lookup, once per theme and family.
  StreamTheme _withAmbientFontFamily(TextStyle? materialStyle) {
    if (textTheme.bodyDefault.fontFamily != null) return this;

    final TextStyle(:fontFamily, :fontFamilyFallback) = materialStyle ?? const TextStyle();
    if (fontFamily == null) return this;

    final cached = _ambientFontFamilyCache[this];
    if (cached != null && cached.matches(fontFamily, fontFamilyFallback)) return cached.theme;

    final themed = _copyWithTextTheme(textTheme.apply(fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback));
    _ambientFontFamilyCache[this] = (fontFamily: fontFamily, fontFamilyFallback: fontFamilyFallback, theme: themed);
    return themed;
  }

  StreamTheme _copyWithTextTheme(StreamTextTheme textTheme) => copyWith(textTheme: textTheme) as StreamTheme;

  static final _ambientFontFamilyCache = Expando<_AmbientFontFamilyTheme>();

  /// The brightness of this theme.
  ///
  /// For a theme built through the [StreamTheme] factory this always mirrors
  /// `colorScheme.brightness` — the factory asserts the two agree. Only
  /// [StreamTheme.raw] and [copyWith] can set it independently, and a value
  /// that disagrees with [colorScheme] changes nothing about how the theme
  /// renders. Read `colorScheme.brightness` instead.
  @Deprecated('Use colorScheme.brightness instead')
  final Brightness brightness;

  /// The app-wide surface style every component falls back to.
  final StreamSurfaceStyle surfaceStyle;

  /// The Material elevation values for this theme.
  final StreamElevation elevation;

  /// The icons for this theme.
  final StreamIcons icons;

  /// The border radius values for this theme.
  final StreamRadius radius;

  /// The spacing values for this theme.
  final StreamSpacing spacing;

  /// The typography primitives for this theme.
  ///
  /// Contains font sizes, line heights, and font weights.
  /// Used to build [textTheme].
  final StreamTypography typography;

  /// The color scheme for this theme.
  final StreamColorScheme colorScheme;

  /// The semantic text theme for this theme.
  ///
  /// Built from [typography] primitives.
  final StreamTextTheme textTheme;

  /// The box shadow (elevation) values for this theme.
  final StreamBoxShadow boxShadow;

  /// The adaptive menu anchor theme for this theme.
  final StreamAdaptiveMenuAnchorThemeData adaptiveMenuAnchorTheme;

  /// The app bar theme for this theme.
  final StreamAppBarThemeData appBarTheme;

  /// The audio waveform theme for this theme.
  final StreamAudioWaveformThemeData audioWaveformTheme;

  /// The avatar theme for this theme.
  final StreamAvatarThemeData avatarTheme;

  /// The badge count theme for this theme.
  final StreamBadgeCountThemeData badgeCountTheme;

  /// The badge notification theme for this theme.
  final StreamBadgeNotificationThemeData badgeNotificationTheme;

  /// The banner theme for this theme.
  final StreamBannerThemeData bannerTheme;

  /// The bottom app bar theme for this theme.
  final StreamBottomAppBarThemeData bottomAppBarTheme;

  /// The bottom navigation bar theme for this theme.
  final StreamBottomNavBarThemeData bottomNavBarTheme;

  /// The button theme for this theme.
  final StreamButtonThemeData buttonTheme;

  /// The checkbox theme for this theme.
  final StreamCheckboxThemeData checkboxTheme;

  /// The command chip theme for this theme.
  final StreamCommandChipThemeData commandChipTheme;

  /// The context menu theme for this theme.
  final StreamContextMenuThemeData contextMenuTheme;

  /// The context menu action theme for this theme.
  final StreamContextMenuActionThemeData contextMenuActionTheme;

  /// The context menu anchor theme for this theme.
  final StreamContextMenuAnchorThemeData contextMenuAnchorTheme;

  /// The context menu heading theme for this theme.
  final StreamContextMenuHeadingThemeData contextMenuHeadingTheme;

  /// The emoji button theme for this theme.
  final StreamEmojiButtonThemeData emojiButtonTheme;

  /// The emoji chip theme for this theme.
  final StreamEmojiChipThemeData emojiChipTheme;

  /// The empty state theme for this theme.
  final StreamEmptyStateThemeData emptyStateTheme;

  /// The error badge theme for this theme.
  final StreamErrorBadgeThemeData errorBadgeTheme;

  /// The inline link theme for this theme.
  final StreamInlineLinkThemeData inlineLinkTheme;

  /// The inline notification theme for this theme.
  final StreamInlineNotificationThemeData inlineNotificationTheme;

  /// The jump-to-unread button theme for this theme.
  final StreamJumpToUnreadButtonThemeData jumpToUnreadButtonTheme;

  /// The list section header theme for this theme.
  final StreamListSectionHeaderThemeData listSectionHeaderTheme;

  /// The list tile theme for this theme.
  final StreamListTileThemeData listTileTheme;

  /// The media viewer theme for this theme.
  final StreamMediaViewerThemeData mediaViewerTheme;

  /// The composer attachment container theme for this theme.
  final StreamMessageComposerAttachmentThemeData messageComposerAttachmentTheme;

  /// The composer edit-message attachment theme for this theme.
  final StreamMessageComposerEditMessageAttachmentThemeData messageComposerEditMessageAttachmentTheme;

  /// The composer file attachment theme for this theme.
  final StreamMessageComposerFileAttachmentThemeData messageComposerFileAttachmentTheme;

  /// The composer link preview attachment theme for this theme.
  final StreamMessageComposerLinkPreviewAttachmentThemeData messageComposerLinkPreviewAttachmentTheme;

  /// The composer media attachment theme for this theme.
  final StreamMessageComposerMediaAttachmentThemeData messageComposerMediaAttachmentTheme;

  /// The composer reply attachment theme for this theme.
  final StreamMessageComposerReplyAttachmentThemeData messageComposerReplyAttachmentTheme;

  /// The composer unsupported attachment theme for this theme.
  final StreamMessageComposerUnsupportedAttachmentThemeData messageComposerUnsupportedAttachmentTheme;

  /// The message item theme for this theme.
  ///
  /// Provides resolver-based styling for message sub-components.
  final StreamMessageItemThemeData messageItemTheme;

  /// The modal dialog theme for this theme.
  final StreamModalDialogThemeData modalDialogTheme;

  /// The modal header theme for this theme.
  final StreamModalHeaderThemeData modalHeaderTheme;

  /// The modal window theme for this theme.
  final StreamModalWindowThemeData modalWindowTheme;

  /// The text input theme for this theme.
  final StreamTextInputThemeData textInputTheme;

  /// The online indicator theme for this theme.
  final StreamOnlineIndicatorThemeData onlineIndicatorTheme;

  /// The playback speed toggle theme for this theme.
  final StreamPlaybackSpeedToggleThemeData playbackSpeedToggleTheme;

  /// The progress bar theme for this theme.
  final StreamProgressBarThemeData progressBarTheme;

  /// The radio button theme for this theme.
  final StreamRadioButtonThemeData radioButtonTheme;

  /// The reaction picker theme for this theme.
  final StreamReactionPickerThemeData reactionPickerTheme;

  /// The reaction theme for this theme.
  final StreamReactionsThemeData reactionsTheme;

  /// The search input theme for this theme.
  final StreamSearchInputThemeData searchInputTheme;

  /// The select input theme for this theme.
  final StreamSelectInputThemeData selectInputTheme;

  /// The sheet header theme for this theme.
  final StreamSheetHeaderThemeData sheetHeaderTheme;

  /// The sheet theme for this theme.
  final StreamSheetThemeData sheetTheme;

  /// The skeleton theme for this theme.
  final StreamSkeletonLoadingThemeData skeletonLoadingTheme;

  /// The snackbar theme for this theme.
  final StreamSnackbarThemeData snackbarTheme;

  /// The split button theme for this theme.
  final StreamSplitButtonThemeData splitButtonTheme;

  /// The stepper theme for this theme.
  final StreamStepperThemeData stepperTheme;

  /// The switch theme for this theme.
  final StreamSwitchThemeData switchTheme;

  /// The tab bar theme for this theme.
  final StreamTabBarThemeData tabBarTheme;

  /// The typing indicator dots theme for this theme.
  final StreamTypingIndicatorDotsThemeData typingIndicatorDotsTheme;

  /// Creates a copy of this theme but with platform-dependent primitives
  /// recomputed for the given [platform].
  ///
  /// All other values including component-level theme customizations are
  /// preserved.
  ///
  /// {@tool snippet}
  ///
  /// Apply iOS platform to an existing theme:
  ///
  /// ```dart
  /// final theme = StreamTheme.light();
  /// final iosTheme = theme.applyPlatform(TargetPlatform.iOS);
  /// ```
  /// {@end-tool}
  StreamTheme applyPlatform(TargetPlatform platform) {
    final newTypography = StreamTypography(platform: platform);
    final newTextTheme = StreamTextTheme(typography: newTypography).apply(
      color: colorScheme.systemText,
      fontFamily: textTheme.bodyDefault.fontFamily,
      fontFamilyFallback: textTheme.bodyDefault.fontFamilyFallback,
    );

    return StreamTheme.raw(
      // ignore: deprecated_member_use_from_same_package
      brightness: brightness,
      surfaceStyle: surfaceStyle,
      elevation: elevation,
      icons: icons,
      radius: radius,
      spacing: spacing,
      typography: newTypography,
      colorScheme: colorScheme,
      textTheme: newTextTheme,
      boxShadow: boxShadow,
      adaptiveMenuAnchorTheme: adaptiveMenuAnchorTheme,
      appBarTheme: appBarTheme,
      audioWaveformTheme: audioWaveformTheme,
      avatarTheme: avatarTheme,
      badgeCountTheme: badgeCountTheme,
      badgeNotificationTheme: badgeNotificationTheme,
      bannerTheme: bannerTheme,
      bottomAppBarTheme: bottomAppBarTheme,
      bottomNavBarTheme: bottomNavBarTheme,
      buttonTheme: buttonTheme,
      checkboxTheme: checkboxTheme,
      commandChipTheme: commandChipTheme,
      contextMenuTheme: contextMenuTheme,
      contextMenuActionTheme: contextMenuActionTheme,
      contextMenuAnchorTheme: contextMenuAnchorTheme,
      contextMenuHeadingTheme: contextMenuHeadingTheme,
      emojiButtonTheme: emojiButtonTheme,
      emojiChipTheme: emojiChipTheme,
      emptyStateTheme: emptyStateTheme,
      errorBadgeTheme: errorBadgeTheme,
      inlineLinkTheme: inlineLinkTheme,
      inlineNotificationTheme: inlineNotificationTheme,
      jumpToUnreadButtonTheme: jumpToUnreadButtonTheme,
      listSectionHeaderTheme: listSectionHeaderTheme,
      listTileTheme: listTileTheme,
      mediaViewerTheme: mediaViewerTheme,
      messageComposerAttachmentTheme: messageComposerAttachmentTheme,
      messageComposerEditMessageAttachmentTheme: messageComposerEditMessageAttachmentTheme,
      messageComposerFileAttachmentTheme: messageComposerFileAttachmentTheme,
      messageComposerLinkPreviewAttachmentTheme: messageComposerLinkPreviewAttachmentTheme,
      messageComposerMediaAttachmentTheme: messageComposerMediaAttachmentTheme,
      messageComposerReplyAttachmentTheme: messageComposerReplyAttachmentTheme,
      messageComposerUnsupportedAttachmentTheme: messageComposerUnsupportedAttachmentTheme,
      messageItemTheme: messageItemTheme,
      modalDialogTheme: modalDialogTheme,
      modalHeaderTheme: modalHeaderTheme,
      modalWindowTheme: modalWindowTheme,
      textInputTheme: textInputTheme,
      onlineIndicatorTheme: onlineIndicatorTheme,
      playbackSpeedToggleTheme: playbackSpeedToggleTheme,
      progressBarTheme: progressBarTheme,
      radioButtonTheme: radioButtonTheme,
      reactionPickerTheme: reactionPickerTheme,
      reactionsTheme: reactionsTheme,
      searchInputTheme: searchInputTheme,
      selectInputTheme: selectInputTheme,
      sheetHeaderTheme: sheetHeaderTheme,
      sheetTheme: sheetTheme,
      skeletonLoadingTheme: skeletonLoadingTheme,
      snackbarTheme: snackbarTheme,
      splitButtonTheme: splitButtonTheme,
      stepperTheme: stepperTheme,
      switchTheme: switchTheme,
      tabBarTheme: tabBarTheme,
      typingIndicatorDotsTheme: typingIndicatorDotsTheme,
    );
  }
}

typedef _AmbientFontFamilyTheme = ({String fontFamily, List<String>? fontFamilyFallback, StreamTheme theme});

extension on _AmbientFontFamilyTheme {
  bool matches(String fontFamily, List<String>? fontFamilyFallback) =>
      this.fontFamily == fontFamily && listEquals(this.fontFamilyFallback, fontFamilyFallback);
}
