import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/chat.dart';

void main() {
  testWidgets('a trailing inline link takes the trailing text color', (tester) async {
    await tester.pumpWidget(_wrap(_annotation()));

    expect(_styleOf(tester, 'View').color, _linkColor);
  });

  testWidgets('a trailing inline link takes the trailing text size', (tester) async {
    await tester.pumpWidget(_wrap(_annotation()));

    final textTheme = StreamTheme.of(tester.element(find.text('View'))).textTheme;
    expect(_styleOf(tester, 'View').fontSize, textTheme.metadataDefault.fontSize);
  });

  testWidgets('a trailing inline link underlines while hovered', (tester) async {
    await tester.pumpWidget(_wrap(_annotation()));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('View')));
    await tester.pump();

    expect(_styleOf(tester, 'View').decoration, TextDecoration.underline);
  });

  testWidgets('a trailing inline link calls its own onPressed', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(_wrap(_annotation(onPressed: () => pressed++)));

    await tester.tap(find.text('View'));

    expect(pressed, 1);
  });

  testWidgets('a disabled trailing inline link takes the disabled color', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamMessageAnnotation(
          label: const Text('Also sent in channel'),
          trailing: StreamInlineLink(label: const Text('View')),
          style: StreamMessageAnnotationStyle.from(trailingTextColor: _linkColor),
        ),
      ),
    );

    final colorScheme = StreamTheme.of(tester.element(find.text('View'))).colorScheme;
    expect(_styleOf(tester, 'View').color, colorScheme.textDisabled);
  });
}

const _linkColor = Color(0xFF7A00E6);

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: Scaffold(
      body: StreamMessageLayout(
        data: const StreamMessageLayoutData(),
        child: Align(alignment: AlignmentDirectional.topStart, child: child),
      ),
    ),
  );
}

Widget _annotation({VoidCallback? onPressed}) {
  return StreamMessageAnnotation(
    label: const Text('Also sent in channel'),
    separator: StreamMessageAnnotation.separator,
    trailing: StreamInlineLink(label: const Text('View'), onPressed: onPressed ?? () {}),
    style: StreamMessageAnnotationStyle.from(trailingTextColor: _linkColor),
  );
}

TextStyle _styleOf(WidgetTester tester, String text) => DefaultTextStyle.of(tester.element(find.text(text))).style;
