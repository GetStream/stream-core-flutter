import 'package:flutter/widgets.dart';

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
import 'stream_theme.dart';

/// Extension on [BuildContext] for convenient access to [StreamTheme].
///
/// {@tool snippet}
///
/// Access theme properties directly from context:
///
/// ```dart
/// @override
/// Widget build(BuildContext context) {
///   return Container(
///     color: context.streamColorScheme.backgroundPrimary,
///     padding: EdgeInsets.all(context.streamSpacing.md),
///     child: Text('Hello', style: context.streamTextTheme.bodyDefault),
///   );
/// }
/// ```
/// {@end-tool}
extension StreamThemeExtension on BuildContext {
  /// Returns the [StreamTheme] from the closest ancestor.
  ///
  /// If no [StreamTheme] is found, returns a default theme based on
  /// the current [Theme]'s brightness.
  StreamTheme get streamTheme => StreamTheme.of(this);

  /// Returns the [StreamColorScheme] from the current theme.
  StreamColorScheme get streamColorScheme => streamTheme.colorScheme;

  /// Returns the [StreamIcons] from the current theme.
  StreamIcons get streamIcons => streamTheme.icons;

  /// Returns the [StreamTextTheme] from the current theme.
  StreamTextTheme get streamTextTheme => streamTheme.textTheme;

  /// Returns the [StreamTypography] from the current theme.
  StreamTypography get streamTypography => streamTheme.typography;

  /// Returns the [StreamRadius] from the current theme.
  StreamRadius get streamRadius => streamTheme.radius;

  /// Returns the [StreamSpacing] from the current theme.
  StreamSpacing get streamSpacing => streamTheme.spacing;

  /// Returns the [StreamElevation] from the current theme.
  StreamElevation get streamElevation => streamTheme.elevation;

  /// Returns the app-wide [StreamSurfaceStyle] from the current theme.
  StreamSurfaceStyle get streamSurfaceStyle => streamTheme.surfaceStyle;

  /// Returns the [StreamBoxShadow] from the current theme.
  StreamBoxShadow get streamBoxShadow => streamTheme.boxShadow;

  /// Returns the [StreamAdaptiveMenuAnchorThemeData] from the nearest ancestor.
  StreamAdaptiveMenuAnchorThemeData get streamAdaptiveMenuAnchorTheme => StreamAdaptiveMenuAnchorTheme.of(this);

  /// Returns the [StreamAppBarThemeData] from the nearest ancestor.
  StreamAppBarThemeData get streamAppBarTheme => StreamAppBarTheme.of(this);

  /// Returns the [StreamAudioWaveformThemeData] from the nearest ancestor.
  StreamAudioWaveformThemeData get streamAudioWaveformTheme => StreamAudioWaveformTheme.of(this);

  /// Returns the [StreamAvatarThemeData] from the nearest ancestor.
  StreamAvatarThemeData get streamAvatarTheme => StreamAvatarTheme.of(this);

  /// Returns the [StreamBadgeCountThemeData] from the nearest ancestor.
  StreamBadgeCountThemeData get streamBadgeCountTheme => StreamBadgeCountTheme.of(this);

  /// Returns the [StreamBadgeNotificationThemeData] from the nearest ancestor.
  StreamBadgeNotificationThemeData get streamBadgeNotificationTheme => StreamBadgeNotificationTheme.of(this);

  /// Returns the [StreamBannerThemeData] from the nearest ancestor.
  StreamBannerThemeData get streamBannerTheme => StreamBannerTheme.of(this);

  /// Returns the [StreamBottomAppBarThemeData] from the nearest ancestor.
  StreamBottomAppBarThemeData get streamBottomAppBarTheme => StreamBottomAppBarTheme.of(this);

  /// Returns the [StreamBottomNavBarThemeData] from the nearest ancestor.
  StreamBottomNavBarThemeData get streamBottomNavBarTheme => StreamBottomNavBarTheme.of(this);

  /// Returns the [StreamButtonThemeData] from the nearest ancestor.
  StreamButtonThemeData get streamButtonTheme => StreamButtonTheme.of(this);

  /// Returns the [StreamCheckboxThemeData] from the nearest ancestor.
  StreamCheckboxThemeData get streamCheckboxTheme => StreamCheckboxTheme.of(this);

  /// Returns the [StreamCommandChipThemeData] from the nearest ancestor.
  StreamCommandChipThemeData get streamCommandChipTheme => StreamCommandChipTheme.of(this);

  /// Returns the [StreamContextMenuThemeData] from the nearest ancestor.
  StreamContextMenuThemeData get streamContextMenuTheme => StreamContextMenuTheme.of(this);

  /// Returns the [StreamContextMenuActionThemeData] from the nearest ancestor.
  StreamContextMenuActionThemeData get streamContextMenuActionTheme => StreamContextMenuActionTheme.of(this);

  /// Returns the [StreamContextMenuAnchorThemeData] from the nearest ancestor.
  StreamContextMenuAnchorThemeData get streamContextMenuAnchorTheme => StreamContextMenuAnchorTheme.of(this);

  /// Returns the [StreamContextMenuHeadingThemeData] from the nearest ancestor.
  StreamContextMenuHeadingThemeData get streamContextMenuHeadingTheme => StreamContextMenuHeadingTheme.of(this);

  /// Returns the [StreamEmojiButtonThemeData] from the nearest ancestor.
  StreamEmojiButtonThemeData get streamEmojiButtonTheme => StreamEmojiButtonTheme.of(this);

  /// Returns the [StreamEmojiChipThemeData] from the nearest ancestor.
  StreamEmojiChipThemeData get streamEmojiChipTheme => StreamEmojiChipTheme.of(this);

  /// Returns the [StreamEmptyStateThemeData] from the nearest ancestor.
  StreamEmptyStateThemeData get streamEmptyStateTheme => StreamEmptyStateTheme.of(this);

  /// Returns the [StreamErrorBadgeThemeData] from the nearest ancestor.
  StreamErrorBadgeThemeData get streamErrorBadgeTheme => StreamErrorBadgeTheme.of(this);

  /// Returns the [StreamInlineLinkThemeData] from the nearest ancestor.
  StreamInlineLinkThemeData get streamInlineLinkTheme => StreamInlineLinkTheme.of(this);

  /// Returns the [StreamInlineNotificationThemeData] from the nearest ancestor.
  StreamInlineNotificationThemeData get streamInlineNotificationTheme => StreamInlineNotificationTheme.of(this);

  /// Returns the [StreamJumpToUnreadButtonThemeData] from the nearest ancestor.
  StreamJumpToUnreadButtonThemeData get streamJumpToUnreadButtonTheme => StreamJumpToUnreadButtonTheme.of(this);

  /// Returns the [StreamListSectionHeaderThemeData] from the nearest ancestor.
  StreamListSectionHeaderThemeData get streamListSectionHeaderTheme => StreamListSectionHeaderTheme.of(this);

  /// Returns the [StreamListTileThemeData] from the nearest ancestor.
  StreamListTileThemeData get streamListTileTheme => StreamListTileTheme.of(this);

  /// Returns the [StreamMediaViewerThemeData] from the nearest ancestor.
  StreamMediaViewerThemeData get streamMediaViewerTheme => StreamMediaViewerTheme.of(this);

  /// Returns the [StreamMessageComposerAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerAttachmentThemeData get streamMessageComposerAttachmentTheme =>
      StreamMessageComposerAttachmentTheme.of(this);

  /// Returns the [StreamMessageComposerEditMessageAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerEditMessageAttachmentThemeData get streamMessageComposerEditMessageAttachmentTheme =>
      StreamMessageComposerEditMessageAttachmentTheme.of(this);

  /// Returns the [StreamMessageComposerFileAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerFileAttachmentThemeData get streamMessageComposerFileAttachmentTheme =>
      StreamMessageComposerFileAttachmentTheme.of(this);

  /// Returns the [StreamMessageComposerLinkPreviewAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerLinkPreviewAttachmentThemeData get streamMessageComposerLinkPreviewAttachmentTheme =>
      StreamMessageComposerLinkPreviewAttachmentTheme.of(this);

  /// Returns the [StreamMessageComposerMediaAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerMediaAttachmentThemeData get streamMessageComposerMediaAttachmentTheme =>
      StreamMessageComposerMediaAttachmentTheme.of(this);

  /// Returns the [StreamMessageComposerReplyAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerReplyAttachmentThemeData get streamMessageComposerReplyAttachmentTheme =>
      StreamMessageComposerReplyAttachmentTheme.of(this);

  /// Returns the [StreamMessageComposerUnsupportedAttachmentThemeData] from the nearest ancestor.
  StreamMessageComposerUnsupportedAttachmentThemeData get streamMessageComposerUnsupportedAttachmentTheme =>
      StreamMessageComposerUnsupportedAttachmentTheme.of(this);

  /// Returns the [StreamMessageItemThemeData] from the nearest ancestor.
  StreamMessageItemThemeData get streamMessageItemTheme => StreamMessageItemTheme.of(this);

  /// Returns the [StreamTextInputThemeData] from the nearest ancestor.
  StreamTextInputThemeData get streamTextInputTheme => StreamTextInputTheme.of(this);

  /// Returns the [StreamModalDialogThemeData] from the nearest ancestor.
  StreamModalDialogThemeData get streamModalDialogTheme => StreamModalDialogTheme.of(this);

  /// Returns the [StreamModalHeaderThemeData] from the nearest ancestor.
  StreamModalHeaderThemeData get streamModalHeaderTheme => StreamModalHeaderTheme.of(this);

  /// Returns the [StreamModalWindowThemeData] from the nearest ancestor.
  StreamModalWindowThemeData get streamModalWindowTheme => StreamModalWindowTheme.of(this);

  /// Returns the [StreamOnlineIndicatorThemeData] from the nearest ancestor.
  StreamOnlineIndicatorThemeData get streamOnlineIndicatorTheme => StreamOnlineIndicatorTheme.of(this);

  /// Returns the [StreamPlaybackSpeedToggleThemeData] from the nearest ancestor.
  StreamPlaybackSpeedToggleThemeData get streamPlaybackSpeedToggleTheme => StreamPlaybackSpeedToggleTheme.of(this);

  /// Returns the [StreamProgressBarThemeData] from the nearest ancestor.
  StreamProgressBarThemeData get streamProgressBarTheme => StreamProgressBarTheme.of(this);

  /// Returns the [StreamRadioButtonThemeData] from the nearest ancestor.
  StreamRadioButtonThemeData get streamRadioButtonTheme => StreamRadioButtonTheme.of(this);

  /// Returns the [StreamReactionPickerThemeData] from the nearest ancestor.
  StreamReactionPickerThemeData get streamReactionPickerTheme => StreamReactionPickerTheme.of(this);

  /// Returns the [StreamReactionsThemeData] from the nearest ancestor.
  StreamReactionsThemeData get streamReactionsTheme => StreamReactionsTheme.of(this);

  /// Returns the [StreamSearchInputThemeData] from the nearest ancestor.
  StreamSearchInputThemeData get streamSearchInputTheme => StreamSearchInputTheme.of(this);

  /// Returns the [StreamSelectInputThemeData] from the nearest ancestor.
  StreamSelectInputThemeData get streamSelectInputTheme => StreamSelectInputTheme.of(this);

  /// Returns the [StreamSheetHeaderThemeData] from the nearest ancestor.
  StreamSheetHeaderThemeData get streamSheetHeaderTheme => StreamSheetHeaderTheme.of(this);

  /// Returns the [StreamSheetThemeData] from the nearest ancestor.
  StreamSheetThemeData get streamSheetTheme => StreamSheetTheme.of(this);

  /// Returns the [StreamSkeletonLoadingThemeData] from the nearest ancestor.
  StreamSkeletonLoadingThemeData get streamSkeletonLoadingTheme => StreamSkeletonLoadingTheme.of(this);

  /// Returns the [StreamSnackbarThemeData] from the nearest ancestor.
  StreamSnackbarThemeData get streamSnackbarTheme => StreamSnackbarTheme.of(this);

  /// Returns the [StreamSplitButtonThemeData] from the nearest ancestor.
  StreamSplitButtonThemeData get streamSplitButtonTheme => StreamSplitButtonTheme.of(this);

  /// Returns the [StreamStepperThemeData] from the nearest ancestor.
  StreamStepperThemeData get streamStepperTheme => StreamStepperTheme.of(this);

  /// Returns the [StreamSwitchThemeData] from the nearest ancestor.
  StreamSwitchThemeData get streamSwitchTheme => StreamSwitchTheme.of(this);

  /// Returns the [StreamTabBarThemeData] from the nearest ancestor.
  StreamTabBarThemeData get streamTabBarTheme => StreamTabBarTheme.of(this);

  /// Returns the [StreamTypingIndicatorDotsThemeData] from the nearest ancestor.
  StreamTypingIndicatorDotsThemeData get streamTypingIndicatorDotsTheme => StreamTypingIndicatorDotsTheme.of(this);
}
