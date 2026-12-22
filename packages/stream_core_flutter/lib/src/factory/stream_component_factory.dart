import 'package:flutter/widgets.dart';
import 'package:theme_extensions_builder_annotation/theme_extensions_builder_annotation.dart';

import '../components/accessories/stream_emoji.dart';
import '../components/accessories/stream_file_type_icon.dart';
import '../components/avatar/stream_avatar.dart';
import '../components/avatar/stream_avatar_group.dart';
import '../components/avatar/stream_avatar_stack.dart';
import '../components/badge/stream_badge_count.dart';
import '../components/badge/stream_badge_notification.dart';
import '../components/badge/stream_error_badge.dart';
import '../components/badge/stream_image_source_badge.dart';
import '../components/badge/stream_online_indicator.dart';
import '../components/badge/stream_retry_badge.dart';
import '../components/banner/stream_banner.dart';
import '../components/buttons/stream_button.dart';
import '../components/buttons/stream_emoji_button.dart';
import '../components/buttons/stream_inline_link.dart';
import '../components/buttons/stream_jump_to_unread_button.dart';
import '../components/buttons/stream_split_button.dart';
import '../components/common/stream_checkbox.dart';
import '../components/common/stream_empty_state.dart';
import '../components/common/stream_loading_spinner.dart';
import '../components/common/stream_network_image.dart';
import '../components/common/stream_progress_bar.dart';
import '../components/common/stream_search_input.dart';
import '../components/common/stream_select_input.dart';
import '../components/common/stream_skeleton_loading.dart';
import '../components/common/stream_text_input.dart';
import '../components/common/stream_typing_indicator_dots.dart';
import '../components/context_menu/stream_adaptive_menu_anchor.dart';
import '../components/context_menu/stream_context_menu_action.dart';
import '../components/context_menu/stream_context_menu_anchor.dart';
import '../components/context_menu/stream_context_menu_heading.dart';
import '../components/controls/stream_command_chip.dart';
import '../components/controls/stream_emoji_chip.dart';
import '../components/controls/stream_emoji_chip_bar.dart';
import '../components/controls/stream_playback_speed_toggle.dart';
import '../components/controls/stream_radio_button.dart';
import '../components/controls/stream_stepper.dart';
import '../components/controls/stream_switch.dart';
import '../components/dialog/stream_modal_dialog.dart';
import '../components/dialog/stream_modal_header.dart';
import '../components/dialog/stream_modal_window.dart';
import '../components/inline_notification/stream_inline_notification.dart';
import '../components/list/stream_list_section_header.dart';
import '../components/list/stream_list_tile.dart';
import '../components/media_viewer/stream_media_viewer.dart';
import '../components/message/stream_message_annotation.dart';
import '../components/message/stream_message_bubble.dart';
import '../components/message/stream_message_content.dart';
import '../components/message/stream_message_metadata.dart';
import '../components/message/stream_message_replies.dart';
import '../components/message/stream_message_text.dart';
import '../components/message_composer/attachment/stream_message_composer_attachment.dart';
import '../components/message_composer/attachment/stream_message_composer_edit_message_attachment.dart';
import '../components/message_composer/attachment/stream_message_composer_file_attachment.dart';
import '../components/message_composer/attachment/stream_message_composer_link_preview_attachment.dart';
import '../components/message_composer/attachment/stream_message_composer_media_attachment.dart';
import '../components/message_composer/attachment/stream_message_composer_reply_attachment.dart';
import '../components/message_composer/attachment/stream_message_composer_unsupported_attachment.dart';
import '../components/reaction/stream_reaction_picker.dart';
import '../components/reaction/stream_reactions.dart';
import '../components/snackbar/stream_snackbar.dart';
import '../components/toolbar/stream_app_bar.dart';
import '../components/toolbar/stream_bottom_app_bar.dart';
import '../components/toolbar/stream_bottom_nav_bar.dart';
import '../components/toolbar/stream_sheet_header.dart';
import '../components/toolbar/stream_tab_bar.dart';

part 'stream_component_factory.g.theme.dart';

/// Provides component builders to descendant Stream widgets.
///
/// Wrap a subtree with [StreamComponentFactory] to customize how Stream
/// components are rendered. Access the builders using
/// [StreamComponentFactory.of], [StreamComponentFactory.maybeOf], or the
/// [BuildContext] extension
/// [StreamComponentFactoryExtension.streamComponentFactory].
///
/// The nearest [StreamComponentFactory] ancestor takes precedence - nested
/// factories completely override their parents rather than merging.
///
/// {@tool snippet}
///
/// Override button rendering for a subtree:
///
/// ```dart
/// StreamComponentFactory(
///   builders: StreamComponentBuilders(
///     button: (context, props) => MyCustomButton(props: props),
///   ),
///   child: Column(
///     children: [
///       StreamButton(label: 'Uses custom builder'),
///       StreamFileTypeIcon(type: StreamFileType.pdf), // Uses default
///     ],
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamComponentBuilders], which holds the builder functions.
///  * [StreamButton], [StreamFileTypeIcon], widgets affected by this factory.
class StreamComponentFactory extends InheritedWidget {
  /// Creates a component factory that controls rendering of descendant widgets.
  const StreamComponentFactory({
    super.key,
    required this.builders,
    required super.child,
  });

  /// The component builders for descendant widgets.
  final StreamComponentBuilders builders;

  /// Finds the [StreamComponentBuilders] from the closest
  /// [StreamComponentFactory] ancestor that encloses the given context.
  ///
  /// This will return a default empty [StreamComponentBuilders] if no [StreamComponentFactory] is found
  ///
  /// Typical usage:
  ///
  /// ```dart
  /// final builders = StreamComponentFactory.of(context);
  /// ```
  ///
  /// If you're calling this in the same `build()` method that creates the
  /// `StreamComponentFactory`, consider using a `Builder` or refactoring into
  /// a separate widget to obtain a context below the [StreamComponentFactory].
  static StreamComponentBuilders of(BuildContext context) {
    final streamComponentFactory = context.dependOnInheritedWidgetOfExactType<StreamComponentFactory>();
    return streamComponentFactory?.builders ?? StreamComponentBuilders();
  }

  @override
  bool updateShouldNotify(StreamComponentFactory oldWidget) => builders != oldWidget.builders;
}

/// A function type that builds a widget from a [BuildContext] and typed props.
///
/// Used by [StreamComponentBuilders] to define custom component builders.
typedef StreamComponentBuilder<T> = Widget Function(BuildContext context, T props);

/// A collection of builders for customizing Stream component rendering.
///
/// All builders are nullable - when null, the component uses its default
/// implementation.
///
/// {@tool snippet}
///
/// Create builders with custom button implementation:
///
/// ```dart
/// final builders = StreamComponentBuilders(
///   button: (context, props) => MyCustomButton(props: props),
/// );
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// Register a custom component builder via [extensions]:
///
/// ```dart
/// final builders = StreamComponentBuilders(
///   extensions: [
///     StreamComponentBuilderExtension<StreamMessageProps>(
///       builder: (context, props) => MyCustomMessage(props: props),
///     ),
///   ],
/// );
/// ```
///
/// Then retrieve it with [extension]:
///
/// ```dart
/// final builder = StreamComponentFactory.of(context).extension<StreamMessageProps>();
/// if (builder != null) return builder(context, props);
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamComponentFactory], which provides builders to descendants.
///  * [StreamComponentBuilderExtension], which wraps a custom component builder.
@immutable
@ThemeGen(constructor: 'raw')
class StreamComponentBuilders with _$StreamComponentBuilders {
  /// Creates component builders with optional custom implementations.
  ///
  /// Any builder not provided (null) will cause the component to use its
  /// default implementation.
  ///
  /// [extensions] accepts an [Iterable] of [StreamComponentBuilderExtension] instances, which are
  /// converted to a map keyed by [StreamComponentBuilderExtension.type] internally.
  factory StreamComponentBuilders({
    StreamComponentBuilder<StreamAdaptiveMenuAnchorProps>? adaptiveMenuAnchor,
    StreamComponentBuilder<StreamAppBarProps>? appBar,
    StreamComponentBuilder<StreamAvatarProps>? avatar,
    StreamComponentBuilder<StreamBottomAppBarProps>? bottomAppBar,
    StreamComponentBuilder<StreamBottomNavBarProps>? bottomNavBar,
    StreamComponentBuilder<StreamAvatarGroupProps>? avatarGroup,
    StreamComponentBuilder<StreamAvatarStackProps>? avatarStack,
    StreamComponentBuilder<StreamBadgeCountProps>? badgeCount,
    StreamComponentBuilder<StreamBadgeNotificationProps>? badgeNotification,
    StreamComponentBuilder<StreamBannerProps>? banner,
    StreamComponentBuilder<StreamButtonProps>? button,
    StreamComponentBuilder<StreamCheckboxProps>? checkbox,
    StreamComponentBuilder<StreamCommandChipProps>? commandChip,
    StreamComponentBuilder<StreamContextMenuActionProps>? contextMenuAction,
    StreamComponentBuilder<StreamContextMenuAnchorProps>? contextMenuAnchor,
    StreamComponentBuilder<StreamContextMenuHeadingProps>? contextMenuHeading,
    StreamComponentBuilder<StreamEmojiProps>? emoji,
    StreamComponentBuilder<StreamEmojiButtonProps>? emojiButton,
    StreamComponentBuilder<StreamEmojiChipProps>? emojiChip,
    StreamComponentBuilder<StreamEmojiChipBarProps>? emojiChipBar,
    StreamComponentBuilder<StreamEmptyStateProps>? emptyState,
    StreamComponentBuilder<StreamErrorBadgeProps>? errorBadge,
    StreamComponentBuilder<StreamFileTypeIconProps>? fileTypeIcon,
    StreamComponentBuilder<StreamInlineLinkProps>? inlineLink,
    StreamComponentBuilder<StreamInlineNotificationProps>? inlineNotification,
    StreamComponentBuilder<StreamListSectionHeaderProps>? listSectionHeader,
    StreamComponentBuilder<StreamListTileProps>? listTile,
    StreamComponentBuilder<StreamLoadingSpinnerProps>? loadingSpinner,
    StreamComponentBuilder<StreamMediaViewerProps>? mediaViewer,
    StreamComponentBuilder<StreamMessageAnnotationProps>? messageAnnotation,
    StreamComponentBuilder<StreamMessageBubbleProps>? messageBubble,
    StreamComponentBuilder<StreamMessageComposerAttachmentProps>? messageComposerAttachment,
    StreamComponentBuilder<StreamMessageComposerEditMessageAttachmentProps>? messageComposerEditMessageAttachment,
    StreamComponentBuilder<StreamMessageComposerFileAttachmentProps>? messageComposerFileAttachment,
    StreamComponentBuilder<StreamMessageComposerLinkPreviewAttachmentProps>? messageComposerLinkPreviewAttachment,
    StreamComponentBuilder<StreamMessageComposerMediaAttachmentProps>? messageComposerMediaAttachment,
    StreamComponentBuilder<StreamMessageComposerReplyAttachmentProps>? messageComposerReplyAttachment,
    StreamComponentBuilder<StreamMessageComposerUnsupportedAttachmentProps>? messageComposerUnsupportedAttachment,
    StreamComponentBuilder<StreamMessageContentProps>? messageContent,
    StreamComponentBuilder<StreamMessageMetadataProps>? messageMetadata,
    StreamComponentBuilder<StreamMessageRepliesProps>? messageReplies,
    StreamComponentBuilder<StreamMessageTextProps>? messageText,
    StreamComponentBuilder<StreamModalDialogProps>? modalDialog,
    StreamComponentBuilder<StreamModalHeaderProps>? modalHeader,
    StreamComponentBuilder<StreamModalWindowProps>? modalWindow,
    StreamComponentBuilder<StreamNetworkImageProps>? networkImage,
    StreamComponentBuilder<StreamOnlineIndicatorProps>? onlineIndicator,
    StreamComponentBuilder<StreamPlaybackSpeedToggleProps>? playbackSpeedToggle,
    StreamComponentBuilder<StreamProgressBarProps>? progressBar,
    StreamComponentBuilder<StreamRadioButtonProps>? radioButton,
    StreamComponentBuilder<StreamReactionPickerProps>? reactionPicker,
    StreamComponentBuilder<StreamReactionsProps>? reactions,
    StreamComponentBuilder<StreamRetryBadgeProps>? retryBadge,
    StreamComponentBuilder<StreamSearchInputProps>? searchInput,
    StreamComponentBuilder<StreamSelectInputProps>? selectInput,
    StreamComponentBuilder<StreamSheetHeaderProps>? sheetHeader,
    StreamComponentBuilder<StreamSkeletonLoadingProps>? skeletonLoading,
    StreamComponentBuilder<StreamSnackbarProps>? snackbar,
    StreamComponentBuilder<StreamSplitButtonProps>? splitButton,
    StreamComponentBuilder<StreamStepperProps>? stepper,
    StreamComponentBuilder<StreamTabBarProps>? tabBar,
    StreamComponentBuilder<StreamTextInputProps>? textInput,
    StreamComponentBuilder<StreamSwitchProps>? toggleSwitch,
    StreamComponentBuilder<StreamTypingIndicatorDotsProps>? typingIndicatorDots,
    StreamComponentBuilder<StreamImageSourceBadgeProps>? imageSourceBadge,
    StreamComponentBuilder<StreamJumpToUnreadButtonProps>? jumpToUnreadButton,
    Iterable<StreamComponentBuilderExtension<Object>>? extensions,
  }) {
    extensions ??= <StreamComponentBuilderExtension<Object>>[];

    return .raw(
      adaptiveMenuAnchor: adaptiveMenuAnchor,
      appBar: appBar,
      avatar: avatar,
      bottomAppBar: bottomAppBar,
      bottomNavBar: bottomNavBar,
      avatarGroup: avatarGroup,
      avatarStack: avatarStack,
      badgeCount: badgeCount,
      badgeNotification: badgeNotification,
      banner: banner,
      button: button,
      checkbox: checkbox,
      commandChip: commandChip,
      contextMenuAction: contextMenuAction,
      contextMenuAnchor: contextMenuAnchor,
      contextMenuHeading: contextMenuHeading,
      emoji: emoji,
      emojiButton: emojiButton,
      emojiChip: emojiChip,
      emojiChipBar: emojiChipBar,
      emptyState: emptyState,
      errorBadge: errorBadge,
      fileTypeIcon: fileTypeIcon,
      inlineLink: inlineLink,
      inlineNotification: inlineNotification,
      listSectionHeader: listSectionHeader,
      listTile: listTile,
      loadingSpinner: loadingSpinner,
      mediaViewer: mediaViewer,
      messageAnnotation: messageAnnotation,
      messageBubble: messageBubble,
      messageComposerAttachment: messageComposerAttachment,
      messageComposerEditMessageAttachment: messageComposerEditMessageAttachment,
      messageComposerFileAttachment: messageComposerFileAttachment,
      messageComposerLinkPreviewAttachment: messageComposerLinkPreviewAttachment,
      messageComposerMediaAttachment: messageComposerMediaAttachment,
      messageComposerReplyAttachment: messageComposerReplyAttachment,
      messageComposerUnsupportedAttachment: messageComposerUnsupportedAttachment,
      messageContent: messageContent,
      messageMetadata: messageMetadata,
      messageReplies: messageReplies,
      messageText: messageText,
      modalDialog: modalDialog,
      modalHeader: modalHeader,
      modalWindow: modalWindow,
      networkImage: networkImage,
      onlineIndicator: onlineIndicator,
      playbackSpeedToggle: playbackSpeedToggle,
      progressBar: progressBar,
      radioButton: radioButton,
      reactionPicker: reactionPicker,
      reactions: reactions,
      retryBadge: retryBadge,
      searchInput: searchInput,
      selectInput: selectInput,
      sheetHeader: sheetHeader,
      skeletonLoading: skeletonLoading,
      snackbar: snackbar,
      splitButton: splitButton,
      stepper: stepper,
      tabBar: tabBar,
      textInput: textInput,
      toggleSwitch: toggleSwitch,
      typingIndicatorDots: typingIndicatorDots,
      imageSourceBadge: imageSourceBadge,
      jumpToUnreadButton: jumpToUnreadButton,
      extensions: _extensionIterableToMap(extensions),
    );
  }

  /// Creates component builders from a pre-built extensions map.
  const StreamComponentBuilders.raw({
    required this.adaptiveMenuAnchor,
    required this.appBar,
    required this.avatar,
    required this.bottomAppBar,
    required this.bottomNavBar,
    required this.avatarGroup,
    required this.avatarStack,
    required this.badgeCount,
    required this.badgeNotification,
    required this.banner,
    required this.button,
    required this.checkbox,
    required this.commandChip,
    required this.contextMenuAction,
    required this.contextMenuAnchor,
    required this.contextMenuHeading,
    required this.emoji,
    required this.emojiButton,
    required this.emojiChip,
    required this.emojiChipBar,
    required this.emptyState,
    required this.errorBadge,
    required this.fileTypeIcon,
    required this.inlineLink,
    required this.inlineNotification,
    required this.listSectionHeader,
    required this.listTile,
    required this.loadingSpinner,
    required this.mediaViewer,
    required this.messageAnnotation,
    required this.messageBubble,
    required this.messageComposerAttachment,
    required this.messageComposerEditMessageAttachment,
    required this.messageComposerFileAttachment,
    required this.messageComposerLinkPreviewAttachment,
    required this.messageComposerMediaAttachment,
    required this.messageComposerReplyAttachment,
    required this.messageComposerUnsupportedAttachment,
    required this.messageContent,
    required this.messageMetadata,
    required this.messageReplies,
    required this.messageText,
    required this.modalDialog,
    required this.modalHeader,
    required this.modalWindow,
    required this.networkImage,
    required this.onlineIndicator,
    required this.playbackSpeedToggle,
    required this.progressBar,
    required this.radioButton,
    required this.reactionPicker,
    required this.reactions,
    required this.retryBadge,
    required this.searchInput,
    required this.selectInput,
    required this.sheetHeader,
    required this.skeletonLoading,
    required this.snackbar,
    required this.splitButton,
    required this.stepper,
    required this.tabBar,
    required this.textInput,
    required this.toggleSwitch,
    required this.typingIndicatorDots,
    required this.imageSourceBadge,
    required this.jumpToUnreadButton,
    required this.extensions,
  });

  /// Arbitrary additions to this builder set.
  ///
  /// To define extensions, pass an [Iterable] of [StreamComponentBuilderExtension] instances to
  /// [StreamComponentBuilders.new].
  ///
  /// To obtain an extension, use [extension].
  ///
  /// See also:
  ///
  ///  * [extension], a convenience function for obtaining a specific extension.
  final Map<Object, StreamComponentBuilderExtension<Object>> extensions;

  /// Used to obtain a [StreamComponentBuilder] from [extensions].
  ///
  /// Obtain with `StreamComponentFactory.of(context).extension<MyProps>()`.
  ///
  /// See [extensions].
  StreamComponentBuilder<T>? extension<T>() => (extensions[T] as StreamComponentBuilderExtension<T>?)?.call;

  /// Custom builder for adaptive menu anchor widgets.
  ///
  /// When null, [StreamAdaptiveMenuAnchor] uses [DefaultStreamAdaptiveMenuAnchor].
  final StreamComponentBuilder<StreamAdaptiveMenuAnchorProps>? adaptiveMenuAnchor;

  /// Custom builder for app bar widgets.
  ///
  /// When null, [StreamAppBar] uses [DefaultStreamAppBar].
  final StreamComponentBuilder<StreamAppBarProps>? appBar;

  /// Custom builder for avatar widgets.
  ///
  /// When null, [StreamAvatar] uses [DefaultStreamAvatar].
  final StreamComponentBuilder<StreamAvatarProps>? avatar;

  /// Custom builder for bottom app bar widgets.
  ///
  /// When null, [StreamBottomAppBar] uses [DefaultStreamBottomAppBar].
  final StreamComponentBuilder<StreamBottomAppBarProps>? bottomAppBar;

  /// Custom builder for bottom navigation bar widgets.
  ///
  /// When null, [StreamBottomNavBar] uses [DefaultStreamBottomNavBar].
  final StreamComponentBuilder<StreamBottomNavBarProps>? bottomNavBar;

  /// Custom builder for avatar group widgets.
  ///
  /// When null, [StreamAvatarGroup] uses [DefaultStreamAvatarGroup].
  final StreamComponentBuilder<StreamAvatarGroupProps>? avatarGroup;

  /// Custom builder for avatar stack widgets.
  ///
  /// When null, [StreamAvatarStack] uses [DefaultStreamAvatarStack].
  final StreamComponentBuilder<StreamAvatarStackProps>? avatarStack;

  /// Custom builder for badge count widgets.
  ///
  /// When null, [StreamBadgeCount] uses [DefaultStreamBadgeCount].
  final StreamComponentBuilder<StreamBadgeCountProps>? badgeCount;

  /// Custom builder for badge notification widgets.
  ///
  /// When null, [StreamBadgeNotification] uses
  /// [DefaultStreamBadgeNotification].
  final StreamComponentBuilder<StreamBadgeNotificationProps>? badgeNotification;

  /// Custom builder for banner widgets.
  ///
  /// When null, [StreamBanner] uses [DefaultStreamBanner].
  final StreamComponentBuilder<StreamBannerProps>? banner;

  /// Custom builder for button widgets.
  ///
  /// When null, [StreamButton] uses [DefaultStreamButton].
  final StreamComponentBuilder<StreamButtonProps>? button;

  /// Custom builder for checkbox widgets.
  ///
  /// When null, [StreamCheckbox] uses [DefaultStreamCheckbox].
  final StreamComponentBuilder<StreamCheckboxProps>? checkbox;

  /// Custom builder for command chip widgets.
  ///
  /// When null, [StreamCommandChip] uses [DefaultStreamCommandChip].
  final StreamComponentBuilder<StreamCommandChipProps>? commandChip;

  /// Custom builder for context menu action widgets.
  ///
  /// When null, [StreamContextMenuAction] uses [DefaultStreamContextMenuAction].
  final StreamComponentBuilder<StreamContextMenuActionProps>? contextMenuAction;

  /// Custom builder for context menu anchor widgets.
  ///
  /// When null, [StreamContextMenuAnchor] uses [DefaultStreamContextMenuAnchor].
  final StreamComponentBuilder<StreamContextMenuAnchorProps>? contextMenuAnchor;

  /// Custom builder for context menu heading widgets.
  ///
  /// When null, [StreamContextMenuHeading] uses [DefaultStreamContextMenuHeading].
  final StreamComponentBuilder<StreamContextMenuHeadingProps>? contextMenuHeading;

  /// Custom builder for emoji widgets.
  ///
  /// When null, [StreamEmoji] uses [DefaultStreamEmoji].
  final StreamComponentBuilder<StreamEmojiProps>? emoji;

  /// Custom builder for emoji button widgets.
  ///
  /// When null, [StreamEmojiButton] uses [DefaultStreamEmojiButton].
  final StreamComponentBuilder<StreamEmojiButtonProps>? emojiButton;

  /// Custom builder for emoji chip widgets.
  ///
  /// When null, [StreamEmojiChip] uses [DefaultStreamEmojiChip].
  final StreamComponentBuilder<StreamEmojiChipProps>? emojiChip;

  /// Custom builder for emoji chip bar widgets.
  ///
  /// When null, [StreamEmojiChipBar] uses [DefaultStreamEmojiChipBar].
  final StreamComponentBuilder<StreamEmojiChipBarProps>? emojiChipBar;

  /// Custom builder for empty state widgets.
  ///
  /// When null, [StreamEmptyState] uses [DefaultStreamEmptyState].
  final StreamComponentBuilder<StreamEmptyStateProps>? emptyState;

  /// Custom builder for error badge widgets.
  ///
  /// When null, [StreamErrorBadge] uses [DefaultStreamErrorBadge].
  final StreamComponentBuilder<StreamErrorBadgeProps>? errorBadge;

  /// Custom builder for file type icon widgets.
  ///
  /// When null, [StreamFileTypeIcon] uses [DefaultStreamFileTypeIcon].
  final StreamComponentBuilder<StreamFileTypeIconProps>? fileTypeIcon;

  /// Custom builder for inline link widgets.
  ///
  /// When null, [StreamInlineLink] uses [DefaultStreamInlineLink].
  final StreamComponentBuilder<StreamInlineLinkProps>? inlineLink;

  /// Custom builder for inline notification widgets.
  ///
  /// When null, [StreamInlineNotification] uses [DefaultStreamInlineNotification].
  final StreamComponentBuilder<StreamInlineNotificationProps>? inlineNotification;

  /// Custom builder for list section header widgets.
  ///
  /// When null, [StreamListSectionHeader] uses [DefaultStreamListSectionHeader].
  final StreamComponentBuilder<StreamListSectionHeaderProps>? listSectionHeader;

  /// Custom builder for list tile widgets.
  ///
  /// When null, [StreamListTile] uses [DefaultStreamListTile].
  final StreamComponentBuilder<StreamListTileProps>? listTile;

  /// Custom builder for loading spinner widgets.
  ///
  /// When null, [StreamLoadingSpinner] uses [DefaultStreamLoadingSpinner].
  final StreamComponentBuilder<StreamLoadingSpinnerProps>? loadingSpinner;

  /// Custom builder for media viewer widgets.
  ///
  /// When null, [StreamMediaViewer] uses [DefaultStreamMediaViewer].
  final StreamComponentBuilder<StreamMediaViewerProps>? mediaViewer;

  /// Custom builder for message annotation widgets.
  ///
  /// When null, [StreamMessageAnnotation] uses [DefaultStreamMessageAnnotation].
  final StreamComponentBuilder<StreamMessageAnnotationProps>? messageAnnotation;

  /// Custom builder for message bubble widgets.
  ///
  /// When null, [StreamMessageBubble] uses [DefaultStreamMessageBubble].
  final StreamComponentBuilder<StreamMessageBubbleProps>? messageBubble;

  /// Custom builder for composer attachment container widgets.
  ///
  /// When null, [StreamMessageComposerAttachment] uses
  /// [DefaultStreamMessageComposerAttachment].
  final StreamComponentBuilder<StreamMessageComposerAttachmentProps>? messageComposerAttachment;

  /// Custom builder for composer edit-message preview attachment widgets.
  ///
  /// When null, [StreamMessageComposerEditMessageAttachment] uses
  /// [DefaultStreamMessageComposerEditMessageAttachment].
  final StreamComponentBuilder<StreamMessageComposerEditMessageAttachmentProps>? messageComposerEditMessageAttachment;

  /// Custom builder for composer file attachment widgets.
  ///
  /// When null, [StreamMessageComposerFileAttachment] uses
  /// [DefaultStreamMessageComposerFileAttachment].
  final StreamComponentBuilder<StreamMessageComposerFileAttachmentProps>? messageComposerFileAttachment;

  /// Custom builder for composer link preview attachment widgets.
  ///
  /// When null, [StreamMessageComposerLinkPreviewAttachment] uses
  /// [DefaultStreamMessageComposerLinkPreviewAttachment].
  final StreamComponentBuilder<StreamMessageComposerLinkPreviewAttachmentProps>? messageComposerLinkPreviewAttachment;

  /// Custom builder for composer media (image/video) attachment widgets.
  ///
  /// When null, [StreamMessageComposerMediaAttachment] uses
  /// [DefaultStreamMessageComposerMediaAttachment].
  final StreamComponentBuilder<StreamMessageComposerMediaAttachmentProps>? messageComposerMediaAttachment;

  /// Custom builder for composer reply preview attachment widgets.
  ///
  /// When null, [StreamMessageComposerReplyAttachment] uses
  /// [DefaultStreamMessageComposerReplyAttachment].
  final StreamComponentBuilder<StreamMessageComposerReplyAttachmentProps>? messageComposerReplyAttachment;

  /// Custom builder for composer unsupported-attachment placeholder widgets.
  ///
  /// When null, [StreamMessageComposerUnsupportedAttachment] uses
  /// [DefaultStreamMessageComposerUnsupportedAttachment].
  final StreamComponentBuilder<StreamMessageComposerUnsupportedAttachmentProps>? messageComposerUnsupportedAttachment;

  /// Custom builder for message content layout widgets.
  ///
  /// When null, [StreamMessageContent] uses [DefaultStreamMessageContent].
  final StreamComponentBuilder<StreamMessageContentProps>? messageContent;

  /// Custom builder for message metadata widgets.
  ///
  /// When null, [StreamMessageMetadata] uses [DefaultStreamMessageMetadata].
  final StreamComponentBuilder<StreamMessageMetadataProps>? messageMetadata;

  /// Custom builder for message replies widgets.
  ///
  /// When null, [StreamMessageReplies] uses [DefaultStreamMessageReplies].
  final StreamComponentBuilder<StreamMessageRepliesProps>? messageReplies;

  /// Custom builder for message text (markdown) widgets.
  ///
  /// When null, [StreamMessageText] uses [DefaultStreamMessageText].
  final StreamComponentBuilder<StreamMessageTextProps>? messageText;

  /// Custom builder for modal dialog widgets.
  ///
  /// When null, [StreamModalDialog] uses [DefaultStreamModalDialog].
  final StreamComponentBuilder<StreamModalDialogProps>? modalDialog;

  /// Custom builder for modal header widgets.
  ///
  /// When null, [StreamModalHeader] uses [DefaultStreamModalHeader].
  final StreamComponentBuilder<StreamModalHeaderProps>? modalHeader;

  /// Custom builder for modal window widgets.
  ///
  /// When null, [StreamModalWindow] uses [DefaultStreamModalWindow].
  final StreamComponentBuilder<StreamModalWindowProps>? modalWindow;

  /// Custom builder for network image widgets.
  ///
  /// When null, [StreamNetworkImage] uses [DefaultStreamNetworkImage].
  final StreamComponentBuilder<StreamNetworkImageProps>? networkImage;

  /// Custom builder for online indicator widgets.
  ///
  /// When null, [StreamOnlineIndicator] uses [DefaultStreamOnlineIndicator].
  final StreamComponentBuilder<StreamOnlineIndicatorProps>? onlineIndicator;

  /// Custom builder for playback speed toggle widgets.
  ///
  /// When null, [StreamPlaybackSpeedToggle] uses
  /// [DefaultStreamPlaybackSpeedToggle].
  final StreamComponentBuilder<StreamPlaybackSpeedToggleProps>? playbackSpeedToggle;

  /// Custom builder for progress bar widgets.
  ///
  /// When null, [StreamProgressBar] uses [DefaultStreamProgressBar].
  final StreamComponentBuilder<StreamProgressBarProps>? progressBar;

  /// Custom builder for radio button widgets.
  ///
  /// Receives the props of a [StreamRadioButton] of any value type. Pass them
  /// on to [DefaultStreamRadioButton] unchanged to keep the radio button
  /// working with its [RadioGroup].
  ///
  /// When null, [StreamRadioButton] uses [DefaultStreamRadioButton].
  final StreamComponentBuilder<StreamRadioButtonProps>? radioButton;

  /// Custom builder for reaction picker widgets.
  ///
  /// When null, [StreamReactionPicker] uses [DefaultStreamReactionPicker].
  final StreamComponentBuilder<StreamReactionPickerProps>? reactionPicker;

  /// Custom builder for reaction widgets.
  ///
  /// When null, [StreamReactions] uses [DefaultStreamReactions].
  final StreamComponentBuilder<StreamReactionsProps>? reactions;

  /// Custom builder for retry badge widgets.
  ///
  /// When null, [StreamRetryBadge] uses [DefaultStreamRetryBadge].
  final StreamComponentBuilder<StreamRetryBadgeProps>? retryBadge;

  /// Custom builder for search input widgets.
  ///
  /// When null, [StreamSearchInput] uses [DefaultStreamSearchInput].
  final StreamComponentBuilder<StreamSearchInputProps>? searchInput;

  /// Custom builder for select input widgets.
  ///
  /// When null, [StreamSelectInput] uses [DefaultStreamSelectInput].
  final StreamComponentBuilder<StreamSelectInputProps>? selectInput;

  /// Custom builder for sheet header widgets.
  ///
  /// When null, [StreamSheetHeader] uses [DefaultStreamSheetHeader].
  final StreamComponentBuilder<StreamSheetHeaderProps>? sheetHeader;

  /// Custom builder for skeleton loading shimmer widgets.
  ///
  /// When null, [StreamSkeletonLoading] uses [DefaultStreamSkeletonLoading].
  final StreamComponentBuilder<StreamSkeletonLoadingProps>? skeletonLoading;

  /// Custom builder for snackbar widgets.
  ///
  /// When null, [StreamSnackbar] uses its built-in pill rendering. Every
  /// snackbar dispatched through a [StreamSnackbarMessenger] passes through
  /// this slot, so embedders can restyle SDK-fired snackbars (or suppress
  /// them by returning `const SizedBox.shrink()`).
  final StreamComponentBuilder<StreamSnackbarProps>? snackbar;

  /// Custom builder for split button widgets.
  ///
  /// When null, [StreamSplitButton] uses [DefaultStreamSplitButton].
  final StreamComponentBuilder<StreamSplitButtonProps>? splitButton;

  /// Custom builder for stepper widgets.
  ///
  /// When null, [StreamStepper] uses [DefaultStreamStepper].
  final StreamComponentBuilder<StreamStepperProps>? stepper;

  /// Custom builder for tab bar widgets.
  ///
  /// When null, [StreamTabBar] uses [DefaultStreamTabBar].
  final StreamComponentBuilder<StreamTabBarProps>? tabBar;

  /// Custom builder for text input widgets.
  ///
  /// When null, [StreamTextInput] uses [DefaultStreamTextInput].
  final StreamComponentBuilder<StreamTextInputProps>? textInput;

  /// Custom builder for switch widgets.
  ///
  /// When null, [StreamSwitch] uses [DefaultStreamSwitch].
  final StreamComponentBuilder<StreamSwitchProps>? toggleSwitch;

  /// Custom builder for typing indicator dots widgets.
  ///
  /// When null, [StreamTypingIndicatorDots] uses [DefaultStreamTypingIndicatorDots].
  final StreamComponentBuilder<StreamTypingIndicatorDotsProps>? typingIndicatorDots;

  /// Custom builder for source badge widgets.
  ///
  /// When null, [StreamImageSourceBadge] uses [DefaultStreamImageSourceBadge].
  final StreamComponentBuilder<StreamImageSourceBadgeProps>? imageSourceBadge;

  /// Custom builder for jump-to-unread button widgets.
  ///
  /// When null, [StreamJumpToUnreadButton] uses
  /// [DefaultStreamJumpToUnreadButton].
  final StreamComponentBuilder<StreamJumpToUnreadButtonProps>? jumpToUnreadButton;

  // Convert the [extensionsIterable] passed to [StreamComponentBuilders.new]
  // to the stored [extensions] map, where each entry's key consists of the extension's type.
  static Map<Object, StreamComponentBuilderExtension<Object>> _extensionIterableToMap(
    Iterable<StreamComponentBuilderExtension<Object>> extensionsIterable,
  ) {
    return <Object, StreamComponentBuilderExtension<Object>>{
      for (final extension in extensionsIterable) extension.type: extension,
    };
  }
}

/// A typed builder extension for [StreamComponentBuilders].
///
/// Wraps a single [StreamComponentBuilder] and uses the Props type [T] as the
/// lookup key. This allows external packages to register custom component
/// builders without modifying the core [StreamComponentBuilders] class.
///
/// {@tool snippet}
///
/// Register a custom message builder:
///
/// ```dart
/// StreamComponentFactory(
///   builders: StreamComponentBuilders(
///     extensions: [
///       StreamComponentBuilderExtension<StreamMessageProps>(
///         builder: (context, props) => MyCustomMessage(props: props),
///       ),
///     ],
///   ),
///   child: child,
/// )
/// ```
///
/// Consume it inside a custom component:
///
/// ```dart
/// final builder = StreamComponentFactory.of(context).extension<StreamMessageProps>();
/// if (builder != null) return builder(context, props);
/// return DefaultStreamMessage(props: props);
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamComponentBuilders], which holds extensions.
///  * [StreamComponentBuilders.extension], for obtaining a specific extension.
@immutable
final class StreamComponentBuilderExtension<T> {
  /// Creates a builder extension for a component with Props type [T].
  const StreamComponentBuilderExtension({
    required this._builder,
  });

  // The internal builder function that creates the widget from the context and props.
  final StreamComponentBuilder<T> _builder;

  /// Invokes the builder with the given [context] and [props].
  Widget call(BuildContext context, T props) => _builder(context, props);

  /// The extension's type, used as the lookup key.
  Object get type => T;
}

/// Extension on [BuildContext] for convenient access to [StreamComponentBuilders].
///
/// {@tool snippet}
///
/// Access component builders from context:
///
/// ```dart
/// final builders = context.streamComponentFactory;
/// final button = builders?.button?.call(context, props);
/// ```
/// {@end-tool}
extension StreamComponentFactoryExtension on BuildContext {
  /// Returns the [StreamComponentBuilders] from the nearest
  /// [StreamComponentFactory] ancestor, or null if none exists.
  ///
  /// This is equivalent to calling [StreamComponentFactory.of].
  StreamComponentBuilders get streamComponentFactory => StreamComponentFactory.of(this);
}
