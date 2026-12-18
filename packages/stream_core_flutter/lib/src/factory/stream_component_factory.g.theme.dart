// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_element

part of 'stream_component_factory.dart';

// **************************************************************************
// ThemeGenGenerator
// **************************************************************************

mixin _$StreamComponentBuilders {
  bool get canMerge => true;

  static StreamComponentBuilders? lerp(
    StreamComponentBuilders? a,
    StreamComponentBuilders? b,
    double t,
  ) {
    if (identical(a, b)) {
      return a;
    }

    if (a == null) {
      return t == 1.0 ? b : null;
    }

    if (b == null) {
      return t == 0.0 ? a : null;
    }

    return StreamComponentBuilders.raw(
      extensions: t < 0.5 ? a.extensions : b.extensions,
      adaptiveMenuAnchor: t < 0.5 ? a.adaptiveMenuAnchor : b.adaptiveMenuAnchor,
      appBar: t < 0.5 ? a.appBar : b.appBar,
      avatar: t < 0.5 ? a.avatar : b.avatar,
      bottomAppBar: t < 0.5 ? a.bottomAppBar : b.bottomAppBar,
      bottomNavBar: t < 0.5 ? a.bottomNavBar : b.bottomNavBar,
      avatarGroup: t < 0.5 ? a.avatarGroup : b.avatarGroup,
      avatarStack: t < 0.5 ? a.avatarStack : b.avatarStack,
      badgeCount: t < 0.5 ? a.badgeCount : b.badgeCount,
      badgeNotification: t < 0.5 ? a.badgeNotification : b.badgeNotification,
      banner: t < 0.5 ? a.banner : b.banner,
      button: t < 0.5 ? a.button : b.button,
      checkbox: t < 0.5 ? a.checkbox : b.checkbox,
      commandChip: t < 0.5 ? a.commandChip : b.commandChip,
      contextMenuAction: t < 0.5 ? a.contextMenuAction : b.contextMenuAction,
      contextMenuAnchor: t < 0.5 ? a.contextMenuAnchor : b.contextMenuAnchor,
      contextMenuHeading: t < 0.5 ? a.contextMenuHeading : b.contextMenuHeading,
      emoji: t < 0.5 ? a.emoji : b.emoji,
      emojiButton: t < 0.5 ? a.emojiButton : b.emojiButton,
      emojiChip: t < 0.5 ? a.emojiChip : b.emojiChip,
      emojiChipBar: t < 0.5 ? a.emojiChipBar : b.emojiChipBar,
      emptyState: t < 0.5 ? a.emptyState : b.emptyState,
      errorBadge: t < 0.5 ? a.errorBadge : b.errorBadge,
      fileTypeIcon: t < 0.5 ? a.fileTypeIcon : b.fileTypeIcon,
      inlineLink: t < 0.5 ? a.inlineLink : b.inlineLink,
      inlineNotification: t < 0.5 ? a.inlineNotification : b.inlineNotification,
      listSectionHeader: t < 0.5 ? a.listSectionHeader : b.listSectionHeader,
      listTile: t < 0.5 ? a.listTile : b.listTile,
      loadingSpinner: t < 0.5 ? a.loadingSpinner : b.loadingSpinner,
      mediaViewer: t < 0.5 ? a.mediaViewer : b.mediaViewer,
      messageAnnotation: t < 0.5 ? a.messageAnnotation : b.messageAnnotation,
      messageBubble: t < 0.5 ? a.messageBubble : b.messageBubble,
      messageComposerAttachment: t < 0.5
          ? a.messageComposerAttachment
          : b.messageComposerAttachment,
      messageComposerEditMessageAttachment: t < 0.5
          ? a.messageComposerEditMessageAttachment
          : b.messageComposerEditMessageAttachment,
      messageComposerFileAttachment: t < 0.5
          ? a.messageComposerFileAttachment
          : b.messageComposerFileAttachment,
      messageComposerLinkPreviewAttachment: t < 0.5
          ? a.messageComposerLinkPreviewAttachment
          : b.messageComposerLinkPreviewAttachment,
      messageComposerMediaAttachment: t < 0.5
          ? a.messageComposerMediaAttachment
          : b.messageComposerMediaAttachment,
      messageComposerReplyAttachment: t < 0.5
          ? a.messageComposerReplyAttachment
          : b.messageComposerReplyAttachment,
      messageComposerUnsupportedAttachment: t < 0.5
          ? a.messageComposerUnsupportedAttachment
          : b.messageComposerUnsupportedAttachment,
      messageContent: t < 0.5 ? a.messageContent : b.messageContent,
      messageMetadata: t < 0.5 ? a.messageMetadata : b.messageMetadata,
      messageReplies: t < 0.5 ? a.messageReplies : b.messageReplies,
      messageText: t < 0.5 ? a.messageText : b.messageText,
      modalDialog: t < 0.5 ? a.modalDialog : b.modalDialog,
      modalHeader: t < 0.5 ? a.modalHeader : b.modalHeader,
      modalWindow: t < 0.5 ? a.modalWindow : b.modalWindow,
      networkImage: t < 0.5 ? a.networkImage : b.networkImage,
      onlineIndicator: t < 0.5 ? a.onlineIndicator : b.onlineIndicator,
      playbackSpeedToggle: t < 0.5
          ? a.playbackSpeedToggle
          : b.playbackSpeedToggle,
      progressBar: t < 0.5 ? a.progressBar : b.progressBar,
      radioButton: t < 0.5 ? a.radioButton : b.radioButton,
      reactionPicker: t < 0.5 ? a.reactionPicker : b.reactionPicker,
      reactions: t < 0.5 ? a.reactions : b.reactions,
      retryBadge: t < 0.5 ? a.retryBadge : b.retryBadge,
      searchInput: t < 0.5 ? a.searchInput : b.searchInput,
      selectInput: t < 0.5 ? a.selectInput : b.selectInput,
      sheetHeader: t < 0.5 ? a.sheetHeader : b.sheetHeader,
      skeletonLoading: t < 0.5 ? a.skeletonLoading : b.skeletonLoading,
      snackbar: t < 0.5 ? a.snackbar : b.snackbar,
      splitButton: t < 0.5 ? a.splitButton : b.splitButton,
      stepper: t < 0.5 ? a.stepper : b.stepper,
      tabBar: t < 0.5 ? a.tabBar : b.tabBar,
      textInput: t < 0.5 ? a.textInput : b.textInput,
      toggleSwitch: t < 0.5 ? a.toggleSwitch : b.toggleSwitch,
      typingIndicatorDots: t < 0.5
          ? a.typingIndicatorDots
          : b.typingIndicatorDots,
      imageSourceBadge: t < 0.5 ? a.imageSourceBadge : b.imageSourceBadge,
      jumpToUnreadButton: t < 0.5 ? a.jumpToUnreadButton : b.jumpToUnreadButton,
    );
  }

  StreamComponentBuilders copyWith({
    Map<Object, StreamComponentBuilderExtension<Object>>? extensions,
    Widget Function(BuildContext, StreamAdaptiveMenuAnchorProps)?
    adaptiveMenuAnchor,
    Widget Function(BuildContext, StreamAppBarProps)? appBar,
    Widget Function(BuildContext, StreamAvatarProps)? avatar,
    Widget Function(BuildContext, StreamBottomAppBarProps)? bottomAppBar,
    Widget Function(BuildContext, StreamBottomNavBarProps)? bottomNavBar,
    Widget Function(BuildContext, StreamAvatarGroupProps)? avatarGroup,
    Widget Function(BuildContext, StreamAvatarStackProps)? avatarStack,
    Widget Function(BuildContext, StreamBadgeCountProps)? badgeCount,
    Widget Function(BuildContext, StreamBadgeNotificationProps)?
    badgeNotification,
    Widget Function(BuildContext, StreamBannerProps)? banner,
    Widget Function(BuildContext, StreamButtonProps)? button,
    Widget Function(BuildContext, StreamCheckboxProps)? checkbox,
    Widget Function(BuildContext, StreamCommandChipProps)? commandChip,
    Widget Function(BuildContext, StreamContextMenuActionProps<Object?>)?
    contextMenuAction,
    Widget Function(BuildContext, StreamContextMenuAnchorProps)?
    contextMenuAnchor,
    Widget Function(BuildContext, StreamContextMenuHeadingProps)?
    contextMenuHeading,
    Widget Function(BuildContext, StreamEmojiProps)? emoji,
    Widget Function(BuildContext, StreamEmojiButtonProps)? emojiButton,
    Widget Function(BuildContext, StreamEmojiChipProps)? emojiChip,
    Widget Function(BuildContext, StreamEmojiChipBarProps<Object?>)?
    emojiChipBar,
    Widget Function(BuildContext, StreamEmptyStateProps)? emptyState,
    Widget Function(BuildContext, StreamErrorBadgeProps)? errorBadge,
    Widget Function(BuildContext, StreamFileTypeIconProps)? fileTypeIcon,
    Widget Function(BuildContext, StreamInlineLinkProps)? inlineLink,
    Widget Function(BuildContext, StreamInlineNotificationProps)?
    inlineNotification,
    Widget Function(BuildContext, StreamListSectionHeaderProps)?
    listSectionHeader,
    Widget Function(BuildContext, StreamListTileProps)? listTile,
    Widget Function(BuildContext, StreamLoadingSpinnerProps)? loadingSpinner,
    Widget Function(BuildContext, StreamMediaViewerProps)? mediaViewer,
    Widget Function(BuildContext, StreamMessageAnnotationProps)?
    messageAnnotation,
    Widget Function(BuildContext, StreamMessageBubbleProps)? messageBubble,
    Widget Function(BuildContext, StreamMessageComposerAttachmentProps)?
    messageComposerAttachment,
    Widget Function(
      BuildContext,
      StreamMessageComposerEditMessageAttachmentProps,
    )?
    messageComposerEditMessageAttachment,
    Widget Function(BuildContext, StreamMessageComposerFileAttachmentProps)?
    messageComposerFileAttachment,
    Widget Function(
      BuildContext,
      StreamMessageComposerLinkPreviewAttachmentProps,
    )?
    messageComposerLinkPreviewAttachment,
    Widget Function(BuildContext, StreamMessageComposerMediaAttachmentProps)?
    messageComposerMediaAttachment,
    Widget Function(BuildContext, StreamMessageComposerReplyAttachmentProps)?
    messageComposerReplyAttachment,
    Widget Function(
      BuildContext,
      StreamMessageComposerUnsupportedAttachmentProps,
    )?
    messageComposerUnsupportedAttachment,
    Widget Function(BuildContext, StreamMessageContentProps)? messageContent,
    Widget Function(BuildContext, StreamMessageMetadataProps)? messageMetadata,
    Widget Function(BuildContext, StreamMessageRepliesProps)? messageReplies,
    Widget Function(BuildContext, StreamMessageTextProps)? messageText,
    Widget Function(BuildContext, StreamModalDialogProps)? modalDialog,
    Widget Function(BuildContext, StreamModalHeaderProps)? modalHeader,
    Widget Function(BuildContext, StreamModalWindowProps)? modalWindow,
    Widget Function(BuildContext, StreamNetworkImageProps)? networkImage,
    Widget Function(BuildContext, StreamOnlineIndicatorProps)? onlineIndicator,
    Widget Function(BuildContext, StreamPlaybackSpeedToggleProps)?
    playbackSpeedToggle,
    Widget Function(BuildContext, StreamProgressBarProps)? progressBar,
    Widget Function(BuildContext, StreamRadioButtonProps<Object?>)? radioButton,
    Widget Function(BuildContext, StreamReactionPickerProps)? reactionPicker,
    Widget Function(BuildContext, StreamReactionsProps)? reactions,
    Widget Function(BuildContext, StreamRetryBadgeProps)? retryBadge,
    Widget Function(BuildContext, StreamSearchInputProps)? searchInput,
    Widget Function(BuildContext, StreamSelectInputProps)? selectInput,
    Widget Function(BuildContext, StreamSheetHeaderProps)? sheetHeader,
    Widget Function(BuildContext, StreamSkeletonLoadingProps)? skeletonLoading,
    Widget Function(BuildContext, StreamSnackbarProps)? snackbar,
    Widget Function(BuildContext, StreamSplitButtonProps)? splitButton,
    Widget Function(BuildContext, StreamStepperProps)? stepper,
    Widget Function(BuildContext, StreamTabBarProps)? tabBar,
    Widget Function(BuildContext, StreamTextInputProps)? textInput,
    Widget Function(BuildContext, StreamSwitchProps)? toggleSwitch,
    Widget Function(BuildContext, StreamTypingIndicatorDotsProps)?
    typingIndicatorDots,
    Widget Function(BuildContext, StreamImageSourceBadgeProps)?
    imageSourceBadge,
    Widget Function(BuildContext, StreamJumpToUnreadButtonProps)?
    jumpToUnreadButton,
  }) {
    final _this = (this as StreamComponentBuilders);

    return StreamComponentBuilders.raw(
      extensions: extensions ?? _this.extensions,
      adaptiveMenuAnchor: adaptiveMenuAnchor ?? _this.adaptiveMenuAnchor,
      appBar: appBar ?? _this.appBar,
      avatar: avatar ?? _this.avatar,
      bottomAppBar: bottomAppBar ?? _this.bottomAppBar,
      bottomNavBar: bottomNavBar ?? _this.bottomNavBar,
      avatarGroup: avatarGroup ?? _this.avatarGroup,
      avatarStack: avatarStack ?? _this.avatarStack,
      badgeCount: badgeCount ?? _this.badgeCount,
      badgeNotification: badgeNotification ?? _this.badgeNotification,
      banner: banner ?? _this.banner,
      button: button ?? _this.button,
      checkbox: checkbox ?? _this.checkbox,
      commandChip: commandChip ?? _this.commandChip,
      contextMenuAction: contextMenuAction ?? _this.contextMenuAction,
      contextMenuAnchor: contextMenuAnchor ?? _this.contextMenuAnchor,
      contextMenuHeading: contextMenuHeading ?? _this.contextMenuHeading,
      emoji: emoji ?? _this.emoji,
      emojiButton: emojiButton ?? _this.emojiButton,
      emojiChip: emojiChip ?? _this.emojiChip,
      emojiChipBar: emojiChipBar ?? _this.emojiChipBar,
      emptyState: emptyState ?? _this.emptyState,
      errorBadge: errorBadge ?? _this.errorBadge,
      fileTypeIcon: fileTypeIcon ?? _this.fileTypeIcon,
      inlineLink: inlineLink ?? _this.inlineLink,
      inlineNotification: inlineNotification ?? _this.inlineNotification,
      listSectionHeader: listSectionHeader ?? _this.listSectionHeader,
      listTile: listTile ?? _this.listTile,
      loadingSpinner: loadingSpinner ?? _this.loadingSpinner,
      mediaViewer: mediaViewer ?? _this.mediaViewer,
      messageAnnotation: messageAnnotation ?? _this.messageAnnotation,
      messageBubble: messageBubble ?? _this.messageBubble,
      messageComposerAttachment:
          messageComposerAttachment ?? _this.messageComposerAttachment,
      messageComposerEditMessageAttachment:
          messageComposerEditMessageAttachment ??
          _this.messageComposerEditMessageAttachment,
      messageComposerFileAttachment:
          messageComposerFileAttachment ?? _this.messageComposerFileAttachment,
      messageComposerLinkPreviewAttachment:
          messageComposerLinkPreviewAttachment ??
          _this.messageComposerLinkPreviewAttachment,
      messageComposerMediaAttachment:
          messageComposerMediaAttachment ??
          _this.messageComposerMediaAttachment,
      messageComposerReplyAttachment:
          messageComposerReplyAttachment ??
          _this.messageComposerReplyAttachment,
      messageComposerUnsupportedAttachment:
          messageComposerUnsupportedAttachment ??
          _this.messageComposerUnsupportedAttachment,
      messageContent: messageContent ?? _this.messageContent,
      messageMetadata: messageMetadata ?? _this.messageMetadata,
      messageReplies: messageReplies ?? _this.messageReplies,
      messageText: messageText ?? _this.messageText,
      modalDialog: modalDialog ?? _this.modalDialog,
      modalHeader: modalHeader ?? _this.modalHeader,
      modalWindow: modalWindow ?? _this.modalWindow,
      networkImage: networkImage ?? _this.networkImage,
      onlineIndicator: onlineIndicator ?? _this.onlineIndicator,
      playbackSpeedToggle: playbackSpeedToggle ?? _this.playbackSpeedToggle,
      progressBar: progressBar ?? _this.progressBar,
      radioButton: radioButton ?? _this.radioButton,
      reactionPicker: reactionPicker ?? _this.reactionPicker,
      reactions: reactions ?? _this.reactions,
      retryBadge: retryBadge ?? _this.retryBadge,
      searchInput: searchInput ?? _this.searchInput,
      selectInput: selectInput ?? _this.selectInput,
      sheetHeader: sheetHeader ?? _this.sheetHeader,
      skeletonLoading: skeletonLoading ?? _this.skeletonLoading,
      snackbar: snackbar ?? _this.snackbar,
      splitButton: splitButton ?? _this.splitButton,
      stepper: stepper ?? _this.stepper,
      tabBar: tabBar ?? _this.tabBar,
      textInput: textInput ?? _this.textInput,
      toggleSwitch: toggleSwitch ?? _this.toggleSwitch,
      typingIndicatorDots: typingIndicatorDots ?? _this.typingIndicatorDots,
      imageSourceBadge: imageSourceBadge ?? _this.imageSourceBadge,
      jumpToUnreadButton: jumpToUnreadButton ?? _this.jumpToUnreadButton,
    );
  }

  StreamComponentBuilders merge(StreamComponentBuilders? other) {
    final _this = (this as StreamComponentBuilders);

    if (other == null || identical(_this, other)) {
      return _this;
    }

    if (!other.canMerge) {
      return other;
    }

    return copyWith(
      extensions: other.extensions,
      adaptiveMenuAnchor: other.adaptiveMenuAnchor,
      appBar: other.appBar,
      avatar: other.avatar,
      bottomAppBar: other.bottomAppBar,
      bottomNavBar: other.bottomNavBar,
      avatarGroup: other.avatarGroup,
      avatarStack: other.avatarStack,
      badgeCount: other.badgeCount,
      badgeNotification: other.badgeNotification,
      banner: other.banner,
      button: other.button,
      checkbox: other.checkbox,
      commandChip: other.commandChip,
      contextMenuAction: other.contextMenuAction,
      contextMenuAnchor: other.contextMenuAnchor,
      contextMenuHeading: other.contextMenuHeading,
      emoji: other.emoji,
      emojiButton: other.emojiButton,
      emojiChip: other.emojiChip,
      emojiChipBar: other.emojiChipBar,
      emptyState: other.emptyState,
      errorBadge: other.errorBadge,
      fileTypeIcon: other.fileTypeIcon,
      inlineLink: other.inlineLink,
      inlineNotification: other.inlineNotification,
      listSectionHeader: other.listSectionHeader,
      listTile: other.listTile,
      loadingSpinner: other.loadingSpinner,
      mediaViewer: other.mediaViewer,
      messageAnnotation: other.messageAnnotation,
      messageBubble: other.messageBubble,
      messageComposerAttachment: other.messageComposerAttachment,
      messageComposerEditMessageAttachment:
          other.messageComposerEditMessageAttachment,
      messageComposerFileAttachment: other.messageComposerFileAttachment,
      messageComposerLinkPreviewAttachment:
          other.messageComposerLinkPreviewAttachment,
      messageComposerMediaAttachment: other.messageComposerMediaAttachment,
      messageComposerReplyAttachment: other.messageComposerReplyAttachment,
      messageComposerUnsupportedAttachment:
          other.messageComposerUnsupportedAttachment,
      messageContent: other.messageContent,
      messageMetadata: other.messageMetadata,
      messageReplies: other.messageReplies,
      messageText: other.messageText,
      modalDialog: other.modalDialog,
      modalHeader: other.modalHeader,
      modalWindow: other.modalWindow,
      networkImage: other.networkImage,
      onlineIndicator: other.onlineIndicator,
      playbackSpeedToggle: other.playbackSpeedToggle,
      progressBar: other.progressBar,
      radioButton: other.radioButton,
      reactionPicker: other.reactionPicker,
      reactions: other.reactions,
      retryBadge: other.retryBadge,
      searchInput: other.searchInput,
      selectInput: other.selectInput,
      sheetHeader: other.sheetHeader,
      skeletonLoading: other.skeletonLoading,
      snackbar: other.snackbar,
      splitButton: other.splitButton,
      stepper: other.stepper,
      tabBar: other.tabBar,
      textInput: other.textInput,
      toggleSwitch: other.toggleSwitch,
      typingIndicatorDots: other.typingIndicatorDots,
      imageSourceBadge: other.imageSourceBadge,
      jumpToUnreadButton: other.jumpToUnreadButton,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    if (other.runtimeType != runtimeType) {
      return false;
    }

    final _this = (this as StreamComponentBuilders);
    final _other = (other as StreamComponentBuilders);

    return _other.extensions == _this.extensions &&
        _other.adaptiveMenuAnchor == _this.adaptiveMenuAnchor &&
        _other.appBar == _this.appBar &&
        _other.avatar == _this.avatar &&
        _other.bottomAppBar == _this.bottomAppBar &&
        _other.bottomNavBar == _this.bottomNavBar &&
        _other.avatarGroup == _this.avatarGroup &&
        _other.avatarStack == _this.avatarStack &&
        _other.badgeCount == _this.badgeCount &&
        _other.badgeNotification == _this.badgeNotification &&
        _other.banner == _this.banner &&
        _other.button == _this.button &&
        _other.checkbox == _this.checkbox &&
        _other.commandChip == _this.commandChip &&
        _other.contextMenuAction == _this.contextMenuAction &&
        _other.contextMenuAnchor == _this.contextMenuAnchor &&
        _other.contextMenuHeading == _this.contextMenuHeading &&
        _other.emoji == _this.emoji &&
        _other.emojiButton == _this.emojiButton &&
        _other.emojiChip == _this.emojiChip &&
        _other.emojiChipBar == _this.emojiChipBar &&
        _other.emptyState == _this.emptyState &&
        _other.errorBadge == _this.errorBadge &&
        _other.fileTypeIcon == _this.fileTypeIcon &&
        _other.inlineLink == _this.inlineLink &&
        _other.inlineNotification == _this.inlineNotification &&
        _other.listSectionHeader == _this.listSectionHeader &&
        _other.listTile == _this.listTile &&
        _other.loadingSpinner == _this.loadingSpinner &&
        _other.mediaViewer == _this.mediaViewer &&
        _other.messageAnnotation == _this.messageAnnotation &&
        _other.messageBubble == _this.messageBubble &&
        _other.messageComposerAttachment == _this.messageComposerAttachment &&
        _other.messageComposerEditMessageAttachment ==
            _this.messageComposerEditMessageAttachment &&
        _other.messageComposerFileAttachment ==
            _this.messageComposerFileAttachment &&
        _other.messageComposerLinkPreviewAttachment ==
            _this.messageComposerLinkPreviewAttachment &&
        _other.messageComposerMediaAttachment ==
            _this.messageComposerMediaAttachment &&
        _other.messageComposerReplyAttachment ==
            _this.messageComposerReplyAttachment &&
        _other.messageComposerUnsupportedAttachment ==
            _this.messageComposerUnsupportedAttachment &&
        _other.messageContent == _this.messageContent &&
        _other.messageMetadata == _this.messageMetadata &&
        _other.messageReplies == _this.messageReplies &&
        _other.messageText == _this.messageText &&
        _other.modalDialog == _this.modalDialog &&
        _other.modalHeader == _this.modalHeader &&
        _other.modalWindow == _this.modalWindow &&
        _other.networkImage == _this.networkImage &&
        _other.onlineIndicator == _this.onlineIndicator &&
        _other.playbackSpeedToggle == _this.playbackSpeedToggle &&
        _other.progressBar == _this.progressBar &&
        _other.radioButton == _this.radioButton &&
        _other.reactionPicker == _this.reactionPicker &&
        _other.reactions == _this.reactions &&
        _other.retryBadge == _this.retryBadge &&
        _other.searchInput == _this.searchInput &&
        _other.selectInput == _this.selectInput &&
        _other.sheetHeader == _this.sheetHeader &&
        _other.skeletonLoading == _this.skeletonLoading &&
        _other.snackbar == _this.snackbar &&
        _other.splitButton == _this.splitButton &&
        _other.stepper == _this.stepper &&
        _other.tabBar == _this.tabBar &&
        _other.textInput == _this.textInput &&
        _other.toggleSwitch == _this.toggleSwitch &&
        _other.typingIndicatorDots == _this.typingIndicatorDots &&
        _other.imageSourceBadge == _this.imageSourceBadge &&
        _other.jumpToUnreadButton == _this.jumpToUnreadButton;
  }

  @override
  int get hashCode {
    final _this = (this as StreamComponentBuilders);

    return Object.hashAll([
      runtimeType,
      _this.extensions,
      _this.adaptiveMenuAnchor,
      _this.appBar,
      _this.avatar,
      _this.bottomAppBar,
      _this.bottomNavBar,
      _this.avatarGroup,
      _this.avatarStack,
      _this.badgeCount,
      _this.badgeNotification,
      _this.banner,
      _this.button,
      _this.checkbox,
      _this.commandChip,
      _this.contextMenuAction,
      _this.contextMenuAnchor,
      _this.contextMenuHeading,
      _this.emoji,
      _this.emojiButton,
      _this.emojiChip,
      _this.emojiChipBar,
      _this.emptyState,
      _this.errorBadge,
      _this.fileTypeIcon,
      _this.inlineLink,
      _this.inlineNotification,
      _this.listSectionHeader,
      _this.listTile,
      _this.loadingSpinner,
      _this.mediaViewer,
      _this.messageAnnotation,
      _this.messageBubble,
      _this.messageComposerAttachment,
      _this.messageComposerEditMessageAttachment,
      _this.messageComposerFileAttachment,
      _this.messageComposerLinkPreviewAttachment,
      _this.messageComposerMediaAttachment,
      _this.messageComposerReplyAttachment,
      _this.messageComposerUnsupportedAttachment,
      _this.messageContent,
      _this.messageMetadata,
      _this.messageReplies,
      _this.messageText,
      _this.modalDialog,
      _this.modalHeader,
      _this.modalWindow,
      _this.networkImage,
      _this.onlineIndicator,
      _this.playbackSpeedToggle,
      _this.progressBar,
      _this.radioButton,
      _this.reactionPicker,
      _this.reactions,
      _this.retryBadge,
      _this.searchInput,
      _this.selectInput,
      _this.sheetHeader,
      _this.skeletonLoading,
      _this.snackbar,
      _this.splitButton,
      _this.stepper,
      _this.tabBar,
      _this.textInput,
      _this.toggleSwitch,
      _this.typingIndicatorDots,
      _this.imageSourceBadge,
      _this.jumpToUnreadButton,
    ]);
  }
}
