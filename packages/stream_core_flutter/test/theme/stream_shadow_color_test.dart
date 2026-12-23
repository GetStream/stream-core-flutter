import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/chat.dart';

void main() {
  const shadowColor = Color(0xFF123456);
  const themeShadowColor = Color(0xFF654321);

  final colorScheme = StreamColorScheme.light(shadowColor: shadowColor);

  final components = <String, Widget Function()>{
    'a floating StreamButton': () => StreamButton(isFloating: true, onPressed: () {}, child: const Text('Send')),
    'a floating StreamAvatar': () => StreamAvatar(isFloating: true, placeholder: (_) => const Text('A')),
    'a floating StreamBottomNavBar': () => StreamBottomNavBar(
      items: const [
        StreamBottomNavBarItem(icon: Icon(Icons.chat), label: 'Chats'),
        StreamBottomNavBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
      ],
      currentIndex: 0,
      onTap: (_) {},
      style: const StreamBottomNavBarStyle(surfaceStyle: .floating),
    ),
    'StreamBadgeCount': () => StreamBadgeCount(label: '5'),
    'StreamSnackbar': () => StreamSnackbar(message: const Text('Message sent')),
    'StreamContextMenu': () => const StreamContextMenu(children: [Text('Reply')]),
    'StreamReactionPicker': () => StreamReactionPicker(items: const []),
    'overlapping StreamReactions': () => StreamReactions.segmented(
      items: const [StreamReactionsItem(emoji: StreamUnicodeEmoji('👍'), count: 3)],
      onReactionPressed: (_) {},
      child: const SizedBox.square(dimension: 100),
    ),
    'StreamJumpToUnreadButton': () => StreamJumpToUnreadButton(
      label: '3 unread',
      onJumpPressed: () {},
      onDismissPressed: () {},
    ),
    'StreamAudioWaveformSliderThumb': () => const StreamAudioWaveformSliderThumb(),
    'an elevated StreamPlaybackSpeedToggle': () => StreamPlaybackSpeedToggle(
      value: .x1,
      onChanged: (_) {},
      style: .from(elevation: 3),
    ),
  };

  for (final MapEntry(key: name, value: build) in components.entries) {
    testWidgets('$name casts its shadow in StreamColorScheme.shadowColor', (tester) async {
      await _pumpWithTheme(tester, StreamTheme(colorScheme: colorScheme), build());

      expect(_castShadowColors(tester), {shadowColor});
    });
  }

  final themes = <String, StreamTheme>{
    'a floating StreamButton': StreamTheme(
      colorScheme: colorScheme,
      buttonTheme: StreamButtonThemeData(
        primary: StreamButtonTypeStyle(solid: .from(shadowColor: themeShadowColor)),
      ),
    ),
    'a floating StreamAvatar': StreamTheme(
      colorScheme: colorScheme,
      avatarTheme: const StreamAvatarThemeData(shadowColor: themeShadowColor),
    ),
    'a floating StreamBottomNavBar': StreamTheme(
      colorScheme: colorScheme,
      bottomNavBarTheme: const StreamBottomNavBarThemeData(
        style: StreamBottomNavBarStyle(shadowColor: themeShadowColor),
      ),
    ),
    'StreamBadgeCount': StreamTheme(
      colorScheme: colorScheme,
      badgeCountTheme: const StreamBadgeCountThemeData(shadowColor: themeShadowColor),
    ),
    'StreamSnackbar': StreamTheme(
      colorScheme: colorScheme,
      snackbarTheme: const StreamSnackbarThemeData(style: StreamSnackbarStyle(shadowColor: themeShadowColor)),
    ),
    'StreamContextMenu': StreamTheme(
      colorScheme: colorScheme,
      contextMenuTheme: const StreamContextMenuThemeData(
        style: StreamContextMenuStyle(shadowColor: themeShadowColor),
      ),
    ),
    'StreamReactionPicker': StreamTheme(
      colorScheme: colorScheme,
      reactionPickerTheme: const StreamReactionPickerThemeData(shadowColor: themeShadowColor),
    ),
    'an elevated StreamPlaybackSpeedToggle': StreamTheme(
      colorScheme: colorScheme,
      playbackSpeedToggleTheme: StreamPlaybackSpeedToggleThemeData(style: .from(shadowColor: themeShadowColor)),
    ),
  };

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('$name prefers the shadow color of its theme', (tester) async {
      await _pumpWithTheme(tester, theme, components[name]!());

      expect(_castShadowColors(tester), {themeShadowColor});
    });
  }

  final avatars = [
    for (final name in ['A', 'B']) StreamAvatar(placeholder: (_) => Text(name)),
  ];
  final avatarCollections = <String, Widget Function()>{
    'StreamAvatarGroup': () => StreamAvatarGroup(isFloating: true, children: avatars),
    'StreamAvatarStack': () => StreamAvatarStack(isFloating: true, children: avatars),
  };

  for (final MapEntry(key: name, value: build) in avatarCollections.entries) {
    testWidgets('a floating $name uses the shadow color of a surrounding StreamAvatarTheme', (tester) async {
      await _pumpWithTheme(
        tester,
        StreamTheme(colorScheme: colorScheme),
        StreamAvatarTheme(
          data: const StreamAvatarThemeData(shadowColor: themeShadowColor),
          child: build(),
        ),
      );

      expect(_castShadowColors(tester), {themeShadowColor});
    });

    testWidgets('a floating $name uses the elevation of a surrounding StreamAvatarTheme', (tester) async {
      await _pumpWithTheme(
        tester,
        StreamTheme(colorScheme: colorScheme),
        StreamAvatarTheme(
          data: const StreamAvatarThemeData(floatingElevation: 11),
          child: build(),
        ),
      );

      final shapes = tester.widgetList<PhysicalShape>(find.byType(PhysicalShape));
      expect({for (final shape in shapes) shape.elevation}, {11.0});
    });
  }
}

Future<void> _pumpWithTheme(WidgetTester tester, StreamTheme theme, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(extensions: [theme]),
      home: Center(child: child),
    ),
  );
}

// The colors of every shadow painted at a non-zero elevation.
Set<Color> _castShadowColors(WidgetTester tester) => {
  for (final shape in tester.widgetList<PhysicalShape>(find.byType(PhysicalShape)))
    if (shape.elevation > 0) shape.shadowColor,
  for (final model in tester.widgetList<PhysicalModel>(find.byType(PhysicalModel)))
    if (model.elevation > 0) model.shadowColor,
};
