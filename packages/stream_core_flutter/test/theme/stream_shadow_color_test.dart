import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/chat.dart';

void main() {
  const shadowColor = Color(0xFF123456);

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
  };

  for (final MapEntry(key: name, value: build) in components.entries) {
    testWidgets('$name casts its shadow in StreamColorScheme.shadowColor', (tester) async {
      await _pumpWithShadowColor(tester, shadowColor, build());

      expect(_castShadowColors(tester), {shadowColor});
    });
  }
}

Future<void> _pumpWithShadowColor(WidgetTester tester, Color shadowColor, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        extensions: [StreamTheme(colorScheme: StreamColorScheme.light(shadowColor: shadowColor))],
      ),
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
