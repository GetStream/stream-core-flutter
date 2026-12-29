## Upcoming

### ✨ Features

- Added `StreamSearchInput` and `StreamSearchInputTheme`, a search field with a clear button.
- Added `StreamListSectionHeader` and `StreamListSectionHeaderTheme`, a header for a group of list items with an
  optional action.
- Added `StreamInlineLink` and `StreamInlineLinkTheme`, tappable link text that fits in a line of text or a header.
- Added `StreamColorScheme.shadowColor`, the color of the shadow under elevated components.
- Added `shadowColor` to the button, avatar, bottom nav bar, snackbar, context menu, reaction picker and playback
  speed toggle themes, to override `StreamColorScheme.shadowColor` for one component.
- Added `elevation` and `shadowColor` to `StreamBadgeCountThemeData`.

### 🐛 Bug Fixes

- `StreamTextInput` is 2px shorter by default and its content sits 1px closer to the edge, matching the design.
- Fixed long or enlarged titles and subtitles overflowing `StreamAppBar`, `StreamSheetHeader` and `StreamBottomAppBar`.
  Each now stays on one line and grows up to 1.34x; set `maxLines` on the `Text` to allow more lines.
- Fixed `StreamPlaybackSpeedToggleStyle.elevation` not drawing a shadow.
- Fixed `StreamAvatarGroup` and `StreamAvatarStack` ignoring the colors and `floatingElevation` of a
  surrounding `StreamAvatarTheme`.
- Fixed the count badge of `StreamAvatarGroup` ignoring a surrounding `StreamBadgeCountTheme`.

### 🔄 Changed

- Elevated components now use `StreamColorScheme.shadowColor` instead of the app's Material shadow color. The default
  light-mode shadow goes from solid black to black at 45%. Set `StreamColorScheme.shadowColor` to keep a custom color.
- `StreamBadgeCount` now takes its shadow from `StreamElevation.level2` and `StreamColorScheme.shadowColor` instead of
  `StreamBoxShadow.elevation2`.

## 0.5.6

### ✨ Features

- Added `StreamBadgeNotification.dot`, a badge that shows a dot instead of a count.
- Added the `checkSquare` icon to `StreamIcons`.
- Added `maxLines` to `StreamSnackbar` and `StreamSnackbarStyle` so a long message can wrap instead of being
  cut to one line.

### 🔄 Changed

- `StreamBadgeNotification` with an empty `label` now shows a half-size bordered dot instead of a
  full-size bordered circle.
- Raised the minimum `cached_network_image_ce` version to `^4.14.0`.
- `StreamSnackbar` now pads the message by 12px top and bottom, so it grows past its minimum height sooner
  at large text scales or with a custom vertical `padding`.

## 0.5.5

### ✨ Features

- Added a `mark` slot to `StreamMessageMetadata`, styled by new `mark*` and
  `separator*` fields on `StreamMessageMetadataStyle`.
- Added `StreamEmptyState` and `StreamEmptyStateTheme`, a placeholder for a place that has nothing in it yet:
  an optional icon over a title, a description and an optional action.
- Added `StreamSelectInput`, a select field with a borderless `StreamSelectInputStyle.ghost`
  variant, and `StreamSelectInputTheme`, both exported from `video.dart`.
- Added `bottomAccessory` to `StreamScaffold`, a widget that floats over the body right above `bottom`.
- Added `StreamRadioButton<T>`, used under a `RadioGroup<T>`, `StreamRadioIndicator` for rows that own
  the tap, and `StreamRadioButtonTheme` to `video.dart`.
- Added `StreamAdaptiveMenuAnchor` and `StreamAdaptiveMenuAnchorTheme`, which present menu sections as an
  anchored menu on desktop and web and as a bottom sheet on Android and iOS, to `video.dart`.
- Added `StreamContextMenuHeading`, a section heading for `StreamContextMenu`, and
  `StreamContextMenuHeadingTheme` to `video.dart`.
- Added `StreamContextMenuAnchor` and `StreamContextMenuAnchorTheme`, which open a
  `StreamContextMenu` from an anchor widget the way `MenuAnchor` does, to `video.dart`.
- Added `side` to `StreamContextMenuActionStyle`. A focused `StreamContextMenuAction` now shows a focus ring.
- Added `selected` to `StreamContextMenuAction`. A `StreamContextMenuAction` with no `onTap` and
  `closeOnActivate: false` is now plain content: not focusable and not a button.
- Added `StreamModalDialog`, `StreamModalHeader`, `showStreamModalDialog`, `StreamBlurScrim`,
  `StreamModalDialogTheme` and `StreamModalHeaderTheme`, a centered modal with a header and footer over a blurred
  scrim, to `video.dart`.
- `StreamModalDialog` uses the design's mobile metrics on Android and iOS and its web metrics on desktop and the web.
- Added `StreamModalWindow`, `StreamModalWindowTab` and `StreamModalWindowTheme`, a modal with a sidebar of tabs that
  shows one tab at a time, to `video.dart`.
- Added `fontFamily` and `fontFamilyFallback` to `StreamTheme`.
- Added `semanticLabel` to `StreamTextInput`, a screen-reader label that
  replaces `labelText` without changing what is drawn.
- Added the `fullscreen` icon to `StreamIcons`.
- Added the `blurOffFill`, `fullscreenExit`, `languageFill`, `qrCodeFill`,
  `sparkle`, `sparkleFill` and `unflag` icons to `StreamIcons`.
- Added `showImage` to `StreamMessageText`, a `StreamMarkdownImagePredicate` that receives each markdown image as a
  `StreamMarkdownImage` and decides whether it is shown as an image.
- Added `spacing` and `iconSize` to `StreamListTileThemeData`.

### 🐛 Bug Fixes

- Fixed 44 `StreamIcons`, such as `copy`, `edit`, `link` and `thread`, not mirroring in right-to-left layouts.
- Fixed component text ignoring the app's font family (`ThemeData.fontFamily`).
- Fixed `StreamSheet` painting lighter than `backgroundElevation1` in dark mode under Material 3.
- Fixed `StreamNetworkImage`, and so `StreamAvatar`, decoding images at full size instead of at the size shown,
  capped at 4096 pixels on a side, except on web and for animated images.
- Fixed `StreamNetworkImage` ignoring its `opacity`, `semanticLabel` and `excludeFromSemantics`.
- Fixed `StreamMessageText` showing nothing when a mention's id is not valid percent-encoding. The mention now
  shows, and `onTapMention` receives the id as written.
- Fixed a regular `StreamScaffold.bottom` overflowing when the on-screen keyboard leaves it less room than its height.

### 🔄 Changed

- `StreamSnackbarMessenger.show` now replaces the current snackbar by default. Pass `replace: false` to queue.
- `StreamSnackbar`'s default margin is now 16 above and below instead of 12. Set `StreamSnackbarStyle.margin` to keep
  the old spacing.
- `StreamSnackbarPopup` inside a `StreamScaffold` now shows its snackbars at the scaffold's edge its `placement`
  names: above `bottom` and `bottomAccessory` for `over`, below the app bar for `under`. Snackbars at the same edge
  replace each other. Use `StreamSnackbarPopup.withState` to keep them next to the popup.
- `StreamMessageMetadata` reverses an end-aligned row to edited, status and
  timestamp, then username (previously username first). Start-aligned rows
  are unchanged.
- `StreamTextInput`'s default border radius is now `StreamRadius.xl` (16) instead of `StreamRadius.lg` (12).
- `StreamListTile` is now 48 tall instead of 56 (54 with a subtitle), with 12 between its slots instead of 8, 2
  between title and subtitle instead of 4, 20px leading and trailing icons and a caption-style description.
- `StreamMessageText` shows markdown images as links, labelled with their alt text or host, unless `showImage`
  allows them; an `imageBuilder` alone no longer shows them.
- Stream text now follows Material's default font family when the app sets
  none, which can render differently on web and desktop.
- `StreamNetworkImage` fails to load an image with more pixels than 8192 by 8192, or an animated image with more
  than 4096 by 4096, except on web.
- `StreamNetworkImage` given both `cacheWidth` and `cacheHeight` fits the image within them, keeping its aspect ratio,
  instead of stretching it to that size.
- `StreamColors.transparent` is now `Colors.transparent` (transparent black)
  instead of transparent white.
- Added `StreamTabBar` and `StreamTabBarTheme`, a row of equal-width tabs, to `video.dart`.

## 0.5.4

### ✨ Features

- Added `onLongPress` to `StreamButton` and `StreamButton.icon`.
- `StreamMessageText` now links a web address written without a scheme, such
  as `example.com`, when it ends in a known top-level domain. It opens over
  `https://`.
- Added `StreamInlineNotification` and `StreamInlineNotificationTheme`, an inline
  message box with info, success, warning and error types.
- Added `StreamBanner` and `StreamBannerTheme`, a full-width strip for
  system-level states such as a lost connection.
- Added `accentPrimarySubtle`, `accentSuccessSubtle`, `accentWarningSubtle`,
  `accentErrorSubtle`, `backgroundInfoSubtle`, `backgroundSuccessSubtle`,
  `backgroundWarningSubtle` and `backgroundErrorSubtle` to `StreamColorScheme`.
- Added the `calendar` and `clockFill` icons to `StreamIcons`.

### 🐛 Bug Fixes

- Fixed `StreamMessageText` not linking a web address right after a quote or
  text in a script written without spaces, such as Chinese.
- Fixed `StreamTextInput` ignoring typed text after the widgets around it, such
  as `leading` and `trailing`, changed while it had focus.
- Fixed `StreamSnackbarHost` and `StreamSnackbarPopup` throwing in debug when
  they mount with a snackbar already queued on their messenger, for example
  after the widget holding them is rebuilt.
- Fixed a snackbar shown with `replace: true` while the previous one was
  animating out never appearing.

### 🔄 Changed

- `StreamMessageText` opens a `www.` address over `https://` instead of
  `http://`.
- Snackbars from a `StreamSnackbarScope` now show inside the `StreamScaffold`
  under it, above its `bottom`. A page without its own `StreamScaffold` shows
  them on the one beneath it.

## 0.5.3

### ✨ Features

- Added `StreamTypingIndicatorDots` and `StreamTypingIndicatorDotsTheme`.
- Added `StreamAvatarStackSize.md` (32px).
- Added `closeOnActivate` to `StreamContextMenuAction`.

### 🐛 Bug Fixes

- Fixed `StreamContextMenuAction` in a `MenuAnchor` closing the dialog
  around it.

### 🔄 Changed

- Improved `StreamMessageText` build performance in long message lists.
- Tapping a `StreamContextMenuAction` in a `MenuAnchor` now closes the menu.
  Pass `closeOnActivate: false` to keep it open.

## 0.5.2

### ✨ Features

- Added the `lowBandwidthFill` icon.
- Added `StreamErrorBadge.style`, taking a `StreamErrorBadgeStyle` — `.error`
  (the default) or `.warning` — and `StreamErrorBadge.showBorder`.
- Added `StreamErrorBadgeTheme` and `StreamErrorBadgeThemeData`, carrying a
  background and foreground color per style.
- Added `StreamColorScheme.backgroundOnElevation` and `borderOnElevation`, for
  controls inside a floating surface such as a menu or popover.
- Added `StreamAvatarSize.xlPlus` (64px), `StreamAvatarSize.xxxl` (104px), `StreamAvatarGroupSize.xxxl` (104px), `StreamOnlineIndicatorSize.xxxl` (24px) and `StreamBadgeCountSize.xl` (56px).
- Added `StreamTextTheme.numericXxl`, used by `StreamBadgeCountSize.xl`.

### 🐛 Bug Fixes

- Fixed `lerp` on theme styles carrying a `WidgetStateBorderSide` throwing a cast
  error. The border side now steps at the midpoint rather than interpolating.
- Fixed `lerp` on a theme style whose border side is set on one end only. It now
  steps at the midpoint instead of applying the non-null side across the whole
  transition.
- Fixed `StreamBadgeNotification` with a `child` swallowing taps on the badge;
  they now reach the child.

### 🔄 Changed

- `StreamColorScheme.accentWarning` — and `borderWarning`, which defaults to it —
  moved from orange to yellow: `#F26D10` → `#F6BF57` light, `#FA922B` → `#FCD579`
  dark. Pair it with a dark foreground.

## 0.5.1

### ✨ Features

- Added `StreamColorScheme.backgroundOverlayDarkStrong`, the design system's `background/core/overlay-dark-strong` token. A heavier version of `backgroundOverlayDark`, for content that has to stay legible on top of arbitrary imagery or video.
- Added `StreamReactions.onReactionLongPressed`, reporting the long-pressed `StreamReactionsItem` — or `null` for the cluster/overflow chip. When null, the chips register no long-press gesture, leaving it to an ancestor.
- Added `StreamSplitButton`, in the two variants the design covers —
  `StreamSplitButtonVariant.regular` and `.destructive`. Each variant carries
  its own `StreamSplitButtonStyle` on `StreamSplitButtonThemeData`, so the two
  can be themed independently.
- Refreshed the icon set from the design tokens and added 44 icons, including a
  filled variant for many existing icons: `blurFill`, `boltFill`,
  `cameraFlipFill`, `captionFill`, `caretDown`, `caretUp`, `copyFill`,
  `darkMode`, `emojiAddFill`, `fullBlurFill`, `fullscreenFill`, `gridFill`,
  `gridPixelFill`, `language`, `leftToRight`, `lightMode`, `menu`,
  `messageBubblesFill`, `moreHorizontal`, `moreVerticalFill`, `noSignFill`,
  `phoneDownFill`, `pinFill`, `pipFill`, `presentDesktopFill`,
  `presentMobileFill`, `questionCircleFill`, `raiseHandFill`,
  `recordLibraryFill`, `recordingFill`, `recordingStopFill`, `settings`,
  `settingsFill`, `slidersFill`, `starFill`, `statsFill`, `unpinFill`,
  `userAddFill`, `userRemoveFill`, `usersFill`, `verifiedFill`, `videoOffFill`,
  `voiceOffFill`, and `xmarkSmall`.
- Added 7 more icons from the design tokens: `gridDefaultFill`,
  `livestreamFill`, `phoneFill`, `speakerBottomFill`, `speakerLeftFill`,
  `speakerRightFill`, and `speakerTopFill`.
- Added a `fix_data.yaml`, so deprecated members can be migrated with
  `dart fix --apply`.
- Added `StreamMessageAnnotation.separator`, a slot between `label` and `trailing` for a punctuation mark, along with a ready-made middle dot to pass to it.

### 🐞 Fixed

- `StreamMessageAnnotation` no longer wraps its `label` mid-sentence when the row is too narrow, stranding the trailing action beside the label's last line. The trailing slot now moves below the label as a whole, and the separator — which separates nothing once the two are on different lines — is dropped. A label too wide even on its own still wraps across as many lines as it needs.

### 🔄 Changed

- Raised the minimum Flutter version to `>=3.44.0` and the Dart SDK to `^3.12.0`.

### 🛑 Breaking / Removals

- Deprecated `StreamIcons.more` / `StreamIconData.more` in favour of
  `moreHorizontal`, which keeps the original artwork. A vertical variant is now
  available as `moreVerticalFill`. Run `dart fix --apply` to migrate.

## 0.5.0

### ✨ Features

- Added `StreamReactions.onReactionPressed`, which reports the pressed `StreamReactionsItem` — or `null` for the cluster/overflow chip, which represents no single reaction. Added an optional `StreamReactionsItem.key` so callers can identify the pressed item.
- Added optional `semanticsLabel` to `StreamAvatar`, `StreamAvatarGroup`, and `StreamAvatarStack`. On `StreamAvatar`, `null` (default) drops the placeholder's initials from the semantics tree via `ExcludeSemantics`; a non-null value exposes it as a labeled image node. On `StreamAvatarGroup` / `StreamAvatarStack`, `null` composes through — each child's own `semanticsLabel` applies — while a non-null value collapses the group into a single labeled image node and hides children and the "+N" overflow badge.
- Added `StreamColorScheme.fromSeed` — builds a complete light or dark color scheme from a single brand color, optionally with a custom chrome color. When chrome is omitted it is derived from the brand hue at `StreamColorScheme.neutralChroma`.
- `StreamColorSwatch.fromColor` now generates shades in the HCT color space instead of HSL. Each shade takes its tone from a fixed ladder measured from the Stream design tokens, so a shade's contrast is predictable regardless of the seed's hue — seeding a light color such as yellow now yields an accent that can carry white text. Two consequences: the seed is no longer reproduced verbatim at shade 500 (it is normalized onto the ladder), and dark scales now mirror the ladder so the seed's tone lands on shade 300, matching the default dark palette.
- Added `StreamScaffold` — a full-page scaffold for regular or floating bars; a floating bar enlarges the body's `MediaQuery.padding` so scrollables inset themselves.
- Added `StreamBottomNavBar` and `StreamBottomNavBarItem` — a bottom navigation bar rendering as a docked bar or a floating pill, themeable via `StreamBottomNavBarTheme`. Its height is `kStreamBottomNavBarHeight`.
- Added `StreamSafeArea` — a `SafeArea` that insets by `max(systemInset, minimum) + margin`, so a pinned surface keeps a gap from the system bars. `StreamSafeArea.driven` animates the inset; `resolveInsets` returns it as a value.
- Added floating-bar support to `StreamAppBar` and `StreamBottomAppBar` via `StreamAppBarStyle.surfaceStyle` / `StreamBottomAppBarStyle.surfaceStyle`, plus `StreamBottomAppBarStyle.floatingBackgroundColor` for the upward fade.
- Each bar publishes its resolved surface style to a `StreamToolbarScope` for its slots, and reports it through a `resolveSurfaceStyle` static so a container can match its layout.
- Added `StreamToolbarButton` — a toolbar action, labelled or icon-only, that takes its look from the enclosing `StreamToolbarScope`; pass `type` to override the resolved shape.
- `StreamMediaViewer` chrome now follows the ambient `StreamSurfaceStyle` — floating over full-bleed media, or docked with the media inset between the bars.
- Added `isFloating` to `StreamAvatar`, `StreamAvatarGroup`, and `StreamAvatarStack`, rendering a Material elevation (`StreamAvatarThemeData.floatingElevation`) instead of a hand-painted shadow.
- Added `streamFloatingFade` helper — a shared `LinearGradient` factory (alpha stops `0xE8/0xA8/0x40/0x00` with solid-fraction support for safe-area zones) used internally by `StreamAppBar`, `StreamBottomNavBar`, and `StreamMessageComposer` floating fade effects.
- Added `isFloating` to the default `StreamButton` constructor — the floating (elevated) appearance was previously reachable only through `StreamButton.icon`. Labelled buttons now get the same treatment: elevation for every type, plus a `backgroundElevation1` fill for `outline` and `ghost`.
- Added `StreamElevation` — the four elevation levels of the design system as logical pixels, for passing to `Material.elevation` or a component theme's `elevation` field. Like `StreamRadius` and `StreamSpacing` it is a theme primitive: reachable as `StreamTheme.elevation` or `context.streamElevation`, overridable per theme through the `StreamTheme` constructor, and lerped on theme transitions. `StreamElevation.none` is a fixed `0` rather than a themeable level, so "flat" cannot be redefined as elevated. `StreamAvatar` and `StreamButton` now resolve their elevations from it instead of hard-coded numbers; the rendered values are unchanged.
- Added `chipStyle` to `StreamReactionsThemeData` for overriding the per-reaction chip appearance (background, size, etc.); it is merged over the default reaction chip style.
- Added `StreamMessagePresentation` and `StreamMessageLayoutData.presentation`, describing whether a message is drawn inline in the list (`standard`) or as a preview above a scrim (`preview`, e.g. the long-press message-actions modal). Read it with `StreamMessageLayout.presentationOf(context)`, or resolve per-presentation styling through `StreamMessageLayoutProperty.resolveWith`. For `preview`, the default metadata (username, timestamp, edited, status), annotation (text, icon, trailing) and replies-label colors now resolve to `StreamColorScheme.textOnAccent` so they stay legible against `StreamColorScheme.backgroundScrim`. Also added `StreamMessageLayoutData.copyWith`.
- `StreamNetworkImage` now caches through a shared cache manager which, on IO platforms, is stored in its own app-scoped directory (isolated from the host app's image cache) with LRU eviction, while other platforms fall back to the library defaults.

### 🐛 Bug Fixes

- Floating buttons (`isFloating: true`) now retain their pill surface (`backgroundElevation1`) when disabled, across all style/type combinations. Previously, outline and ghost variants fell back to transparent when disabled, losing the floating visual.

### ⚠️ Deprecations

- Deprecated `StreamReactions.onPressed` in favor of `onReactionPressed`.
- Deprecated `StreamTheme.brightness`. Read `colorScheme.brightness` instead. The property, and the `brightness` parameter on `copyWith` and `StreamTheme.raw`, all keep working — for a theme built through the `StreamTheme` factory the value still mirrors `colorScheme.brightness`.

## 0.4.1

### ✨ Features

- Added `StreamAccessibilityAutofocus` — behavior-only wrapper that requests screen-reader focus on its child shortly after mount; useful for redirecting focus on route entry.
- Added `StreamSemanticsAnnouncer` — imperative one-shot screen-reader announcement helper.
- Added `StreamSemanticsTransitionAnnouncer` — observes a `Listenable` and dispatches transition announcements to the screen reader.
- Added `labelText` and `helperAffinity` to `StreamTextInput` for a floating label above the field and helper text positioned inside or outside the bordered chassis.
- Added `focusNode` and `autofocus` pass-through on `StreamListTile`.
- Added optional `semanticLabel` to `StreamBadgeNotification`, `StreamFileTypeIcon`, `StreamStepper`, `StreamMessageComposerAttachment`, and `StreamMessageComposerMediaAttachment`.
- Added `excludeHeaderSemantics` to `StreamAppBar` and `StreamSheetHeader` for opting out of the default heading role and route naming on the title.
- Added `onVisible` callback to `StreamSnackbar` — fires after the entrance animation completes (or synchronously when a screen reader is active).

### 🐞 Fixed

- Fixed `StreamButton` icons picking up the host app's `ElevatedButtonThemeData.iconColor` instead of the button's own `foregroundColor`.

## 0.4.0

### ✨ Features

- Split the public API into `package:stream_core_flutter/core.dart` (shared primitives for any Stream SDK) and `package:stream_core_flutter/chat.dart` (chat-only widgets; re-exports `core.dart`); the convenience barrel `package:stream_core_flutter/stream_core_flutter.dart` is now deprecated.
- Added `StreamSnackbar` and `StreamSnackbarTheme` — Stream-styled transient feedback snackbars with a messenger-driven queue.
- Added `StreamIcons.megaphone` and `StreamIcons.shield` (20px) to the icon set.
- Added `StreamMentionType` identifier for supported mention types and options for mention text customisation per type.

## 0.3.0

### 🛑 Breaking / Removals

- Removed `StreamCoreMessageComposer`, `StreamMessageComposerInput`, `StreamMessageComposerInputField`, `StreamCoreMessageComposerInputTrailing`, `StreamVoiceRecordingButton`, `VoiceRecordingCallback`, `StreamMessageComposerInputTrailingState`, and `InputThemeDefaults`. These composer-flow widgets now live entirely in `stream_chat_flutter`. The attachment widgets (`StreamMessageComposerAttachment` and variants) remain in this package.

### ✨ Features

- Added `StreamOnlineIndicatorSize.xxl` (20px) to pair with `StreamAvatarSize.xxl`.
- Added `StreamJumpToUnreadButton` component and `StreamJumpToUnreadButtonTheme`.
- Added `StreamVideoPlayIndicator` component with `StreamVideoPlayIndicatorSize` variants.
- Added `StreamFileTypeIconSize.md` and `StreamFileTypeIconSize.sm` variants.
- Added `trailing` slot to `StreamMessageAnnotation`, with matching `trailingTextStyle`/`trailingTextColor` on `StreamMessageAnnotationStyle`.
- Added `StreamIntrinsicFlex`, `StreamIntrinsicRow`, and `StreamIntrinsicColumn` layout primitives, extending `StreamFlex` with full main-axis flex behavior (`Expanded`, `Flexible`, `MainAxisAlignment`, `MainAxisSize`) and `CrossAxisAlignment.baseline` support while retaining cross-axis shrink-wrapping.
- Added `StreamTapTargetPadding`, a reusable primitive that grows a child's layout and hit-test area to a configurable `minSize` without changing its visual size, with a directional `alignment` that controls which direction the extra tap area extends into.
- Added `StreamSheetHeader` component and `StreamSheetHeaderTheme` for bottom-sheet and modal headers, with platform-aware auto-implied dismissal based on the enclosing route.
- Added `StreamToolbar`, a three-slot layout primitive shared by `StreamAppBar`, `StreamBottomAppBar`, and `StreamSheetHeader` that keeps the title geometrically centred even when leading and trailing widths differ.
- Added `StreamBottomAppBar` and `StreamBottomAppBarTheme`, the bottom counterpart to `StreamAppBar` with the same three-slot (`leading`/`heading`/`trailing`) layout, optional title + subtitle, top hairline border, `SafeArea(top: false)` when primary, and per-slot button style propagation.
- Added `StreamMediaViewer` and `StreamMediaViewerTheme`, a full-screen media chrome controller that composes optional header/footer chrome over an edge-to-edge child, animates the chrome in/out via `showChrome`, and fades to an immersive background when hidden. The theme exposes scoped `appBarStyle`/`bottomAppBarStyle` so descendant chrome bars can be tinted (e.g. light-on-dark over dark media) without touching app-wide themes.
- Added `StreamSheet`, `StreamSheetDragHandle`, `StreamSheetRoute`, `StreamSheetTransition` and the `showStreamSheet` helper — Stream-styled modal bottom sheets with scroll-aware drag-to-dismiss and stacking support. `StreamSheet` can also be used standalone outside the modal route.
- Added `StreamSheetTheme` and `StreamSheetThemeData` (`StreamTheme.sheetTheme`) for theming `StreamSheet` and modal sheets opened with `showStreamSheet`.
- `StreamEmojiPickerSheet.show` now resolves its background color and border radius from the ambient `StreamSheetTheme` so the picker visually matches other Stream-styled sheets by default.
- `StreamLoadingSpinner` now supports determinate progress via a `value` parameter (`0.0`–`1.0`), and renders a completion checkmark when `value` reaches `1.0`. Omit `value` for the existing indeterminate spinning state.
- `StreamCommandChip` is now tappable across its whole surface, not just the × icon.
- `StreamRemoveControl` now meets the 48 dp minimum tap target by default while keeping its 20 dp visible badge anchored to the top-end corner. Exposes `tapTargetSize`, `visualDensity`, and `semanticLabel`, announces itself as a button to screen readers, and shows a click cursor on web/desktop when hovered.
- Added `textAlignVertical` to `StreamTextInput` (and `StreamTextInputProps`) for controlling the vertical alignment of the text within the input.
- Added `cursorColor`, `cursorErrorColor`, `cursorWidth`, `cursorHeight`, and `cursorRadius` to `StreamTextInputStyle` for customizing the text input cursor. `cursorErrorColor` is applied automatically when `helperState` is `StreamHelperState.error`. `StreamMessageComposerInputField` also honors these cursor properties from the theme.
- Exported `DefaultStreamEmoji` so consumers can compose with or wrap the default emoji rendering when overriding via `StreamComponentFactory`.
- Added `StreamMessageComposerEditMessageAttachment`, a preview shown above the composer input while editing a message.
- Added `StreamMessageComposerUnsupportedAttachment`, a placeholder shown for attachments the client cannot render.
- Added a themed `thumbnail` slot to `StreamMessageComposerReplyAttachment` and `StreamMessageComposerEditMessageAttachment`, with matching `thumbnailSize`/`thumbnailShape`/`thumbnailSide` theme fields.
- Added per-widget themes for the message composer attachments: `StreamMessageComposerAttachmentTheme`, `StreamMessageComposerEditMessageAttachmentTheme`, `StreamMessageComposerFileAttachmentTheme`, `StreamMessageComposerLinkPreviewAttachmentTheme`, `StreamMessageComposerMediaAttachmentTheme`, `StreamMessageComposerReplyAttachmentTheme`, and `StreamMessageComposerUnsupportedAttachmentTheme`. All seven are wired into `StreamTheme` with matching `BuildContext` extensions.
- The composer attachment widgets (`StreamMessageComposerAttachment`, `StreamMessageComposerEditMessageAttachment`, `StreamMessageComposerFileAttachment`, `StreamMessageComposerLinkPreviewAttachment`, `StreamMessageComposerMediaAttachment`, `StreamMessageComposerReplyAttachment`, `StreamMessageComposerUnsupportedAttachment`) can now be customized via `StreamComponentFactory` — each exposes a matching builder slot taking its `*Props` configuration object.

### 🐞 Fixed

- Fixed RTL layout for composer input field.
- Fixed RTL layout for audio waveform and waveform slider.
- Fixed `StreamTextInput` stretching vertically when placed inside a parent with bounded `maxHeight` (e.g. `AlertDialog.content`, `Flexible`). The input now always hugs its intrinsic height.
- Fixed `StreamTextInput` content alignment so text and prefix/suffix slots are centered vertically.
- Changed `StreamTextInput` default `textCapitalization` to `TextCapitalization.sentences`.
- Updated `StreamReactionPicker` spacing to match the Figma specification.
- Updated `StreamStepper` button style to match the Figma specification.
- `StreamEmoji` now pins its primary `fontFamily` to the platform's native emoji font (Apple Color Emoji on iOS/macOS, Segoe UI Emoji on Windows, Noto Color Emoji elsewhere) so the existing per-platform `fontSize` correction lines up with the font that actually renders the glyph. `fontFamilyFallback` is unchanged.
- `StreamFileTypeIcon` now centers its SVG inside the icon's render box, so it stays centered when given larger constraints.

### 💥 Breaking Changes

- Unified `StreamRadius` across platforms; removed platform factory, `.raw()`, `.ios`, and `.android`.
- Renamed Stream Icons by removing the size suffix from the icon names.
- Renamed `StreamFileTypeIconSize` variants: `s48` → `xl`, `s40` → `lg`.
- `StreamFlex`, `StreamRow`, and `StreamColumn` now default `mainAxisSize` to `MainAxisSize.min` (was `MainAxisSize.max`). Callers that relied on the widget expanding to fill available space must now pass `mainAxisSize: MainAxisSize.max` explicitly.
- Removed `StreamMessageAnnotation.rich` and `spanTextStyle`/`spanTextColor`; use the new `trailing` slot instead.
- Aligned `StreamButton` API with Flutter's built-in buttons: renamed `label` (`String?`) to required `child` (`Widget`), changed `icon`/`iconLeft`/`iconRight` from `IconData` to `Widget`, and renamed `onTap` to `onPressed`. `StreamButtonProps` mirrors the same renames.
- Redesigned `StreamAppBar` with a slots-based API (`leading`/`title`/`subtitle`/`trailing`) and platform-aware auto-implied leading; replaces the previous Material `AppBar` wrapper. Adds `StreamAppBarStyle`, `StreamAppBarTheme`, and `StreamAppBarThemeData`.
- `placeholder` on `StreamCoreMessageComposer`, `StreamMessageComposerInput`, and `StreamMessageComposerInputField` is now an optional `String?` (was `String` defaulting to `''`, and `required` on `StreamMessageComposerInputField`).
- Removed `StreamMessageTheme`, `StreamMessageThemeData`, and `StreamMessageStyle`; `MessageComposerReplyAttachment` and `MessageComposerLinkPreviewAttachment` now read colors directly from `StreamColorScheme`.
- Renamed `StreamMessageComposerAttachmentContainer` to `StreamMessageComposerAttachment` to mirror the existing `StreamMessageAttachment` naming.
- `StreamMessageComposerAttachment` now uses `shape: OutlinedBorder?` and `side: BorderSide?` (matching `StreamMessageAttachmentStyle`) in place of the previous `borderColor` / `borderRadius` fields and constructor params. Added a `style:` constructor param taking `StreamMessageComposerAttachmentThemeData?` for per-instance overrides; the old `backgroundColor` and `borderColor` widget params are gone.
- Added `style:` per-instance override params to `MessageComposerFileAttachment`, `MessageComposerMediaFileAttachment`, `MessageComposerLinkPreviewAttachment`, and `MessageComposerReplyAttachment`. Renamed `MessageComposerReplyAttachment.style` (the `ReplyStyle` enum slot) to `direction:` so `style:` is free for the theme-data override.
- Renamed the four composer attachment widgets to add the `Stream` prefix: `MessageComposerFileAttachment` → `StreamMessageComposerFileAttachment`, `MessageComposerMediaFileAttachment` → `StreamMessageComposerMediaAttachment` (also dropped the redundant "File" segment), `MessageComposerLinkPreviewAttachment` → `StreamMessageComposerLinkPreviewAttachment`, `MessageComposerReplyAttachment` → `StreamMessageComposerReplyAttachment`.
- Replaced `ReplyStyle` with `StreamReplyDirection` (same `incoming` / `outgoing` values) used by `StreamMessageComposerReplyAttachment.direction`.
- Renamed `StreamMessageComposerLinkPreviewAttachment.media` to `thumbnail`, and `StreamMessageComposerReplyAttachment.trailing` to `thumbnail`.
- Renamed `StreamMessageComposerLinkPreviewAttachmentThemeData` fields: `mediaSize` → `thumbnailSize`, `mediaShape` → `thumbnailShape`, `mediaSide` → `thumbnailSide`.

## 0.2.0

### 💥 Breaking Changes

- Renamed `StreamInputTheme`/`StreamInputThemeData` to `StreamTextInputTheme`/`StreamTextInputThemeData` with a redesigned API
- Renamed `StreamTheme.inputTheme` to `StreamTheme.textInputTheme`
- Removed `alignment` and `offset` from `StreamOnlineIndicatorThemeData` (these are layout concerns, not theme)

### ✨ Features

- Added `child`, `alignment`, and `offset` parameters to `StreamBadgeNotification` for badge-over-child positioning
- Added `child`, `alignment`, and `offset` parameters to `StreamBadgeCount` for badge-over-child positioning
- Added `StreamSwitch` component with platform-aware styling and `style` prop
- Added `StreamTextInput` component with configurable helper text, icons, and validation states
- Added `StreamStepper` component for numeric value adjustment with customizable bounds and `style` prop
- Extended `StreamButtonThemeStyle` with sizing, alignment, padding, and shape options
- Expanded `StreamListTile` with `contentPadding` and text style customization

## 0.1.0

* First release of the Stream Core Flutter package.
* Main content of this package is the Stream Design System for Flutter, but also contains other cross-SDK utilities that depend on Flutter.
