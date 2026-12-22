import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamInlineLink draws the label', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    expect(find.text('See all'), findsOneWidget);
  });

  testWidgets('StreamInlineLink calls onPressed when tapped', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () => pressed++)));

    await tester.tap(find.text('See all'));

    expect(pressed, 1);
  });

  testWidgets('StreamInlineLink calls onPressed when activated with the keyboard', (tester) async {
    var pressed = 0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _wrap(StreamInlineLink(label: const Text('See all'), focusNode: focusNode, onPressed: () => pressed++)),
    );

    focusNode.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(pressed, 1);
  });

  testWidgets('StreamInlineLink is a link for screen readers', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    expect(
      tester.semantics.find(find.text('See all')),
      isSemantics(label: 'See all', isLink: true, isEnabled: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('StreamInlineLink is disabled without onPressed', (tester) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'))));

    expect(
      tester.semantics.find(find.text('See all')),
      isSemantics(label: 'See all', isLink: true, isEnabled: false, hasTapAction: false),
    );
    handle.dispose();
  });

  testWidgets('StreamInlineLink draws the label in the link color', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    expect(_labelStyle(tester).color, _colorSchemeOf(tester).textLink);
  });

  testWidgets('StreamInlineLink draws a disabled label in the disabled color', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'))));

    expect(_labelStyle(tester).color, _colorSchemeOf(tester).textDisabled);
  });

  testWidgets('StreamInlineLink does not underline the label while pressed', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    final gesture = await tester.startGesture(tester.getCenter(find.text('See all')));
    addTearDown(gesture.up);
    await tester.pump();

    expect(_labelStyle(tester).decoration, TextDecoration.none);
  });

  testWidgets('StreamInlineLink underlines the label while hovered', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('See all')));
    await tester.pump();

    expect(_labelStyle(tester).decoration, TextDecoration.underline);
  });

  testWidgets('StreamInlineLink draws the hover underline in the link color, not an inherited one', (tester) async {
    await tester.pumpWidget(
      _wrap(
        DefaultTextStyle(
          style: const TextStyle(decorationColor: Color(0xFF000000)),
          child: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
        ),
      ),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('See all')));
    await tester.pump();

    expect(_labelStyle(tester).decorationColor, _colorSchemeOf(tester).textLink);
  });

  testWidgets('StreamInlineLink draws the hover underline in the decoration color of its style', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamInlineLink(
          label: const Text('See all'),
          textStyle: const TextStyle(decorationColor: Color(0xFFFF0000)),
          onPressed: () {},
        ),
      ),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('See all')));
    await tester.pump();

    expect(_labelStyle(tester).decorationColor, const Color(0xFFFF0000));
  });

  testWidgets('StreamInlineLink stays underlined through a mouse click while hovered', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    final center = tester.getCenter(find.text('See all'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: center);
    await tester.pump();
    await mouse.down(center);
    await tester.pump(const Duration(milliseconds: 200));
    final whilePressed = _labelStyle(tester).decoration;
    await mouse.up();
    await tester.pump();

    expect([whilePressed, _labelStyle(tester).decoration], [TextDecoration.underline, TextDecoration.underline]);
  });

  testWidgets('StreamInlineLink drops the underline when the mouse leaves', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('See all')));
    await tester.pump();
    await mouse.moveTo(Offset.zero);
    await tester.pump();

    expect(_labelStyle(tester).decoration, TextDecoration.none);
  });

  testWidgets('StreamInlineLink does not underline the label while focused', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _wrap(StreamInlineLink(label: const Text('See all'), focusNode: focusNode, onPressed: () {})),
    );

    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    focusNode.requestFocus();
    await tester.pump();

    expect(_labelStyle(tester).decoration, TextDecoration.none);
  });

  testWidgets('StreamInlineLink does not underline the label at rest', (tester) async {
    await tester.pumpWidget(_wrap(StreamInlineLink(label: const Text('See all'), onPressed: () {})));

    expect(_labelStyle(tester).decoration, TextDecoration.none);
  });

  testWidgets('StreamInlineLink uses the text style of its theme', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamInlineLinkTheme(
          data: const StreamInlineLinkThemeData(textStyle: TextStyle(fontSize: 20)),
          child: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
        ),
      ),
    );

    expect(_labelStyle(tester).fontSize, 20);
  });

  testWidgets('StreamInlineLink uses the text color of its theme', (tester) async {
    const purple = Color(0xFF7A00E6);
    await tester.pumpWidget(
      _wrap(
        StreamInlineLinkTheme(
          data: const StreamInlineLinkThemeData(textStyle: TextStyle(color: purple)),
          child: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
        ),
      ),
    );

    expect(_labelStyle(tester).color, purple);
  });

  testWidgets('StreamInlineLink prefers its own style over the theme', (tester) async {
    const purple = Color(0xFF7A00E6);
    const orange = Color(0xFFFF8A00);
    await tester.pumpWidget(
      _wrap(
        StreamInlineLinkTheme(
          data: const StreamInlineLinkThemeData(textStyle: TextStyle(color: purple)),
          child: StreamInlineLink(
            label: const Text('See all'),
            textStyle: const TextStyle(color: orange),
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(_labelStyle(tester).color, orange);
  });

  testWidgets('StreamInlineLink keeps the default size when its style sets only a color', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamInlineLink(
          label: const Text('See all'),
          textStyle: const TextStyle(color: Color(0xFFFF0000)),
          onPressed: () {},
        ),
      ),
    );

    final textTheme = StreamTheme.of(tester.element(find.byType(StreamInlineLink))).textTheme;
    expect(_labelStyle(tester).fontSize, textTheme.captionLinkEmphasis.fontSize);
  });

  testWidgets('StreamInlineLink underlines a hovered label whatever its text style', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamInlineLink(
          label: const Text('See all'),
          textStyle: const TextStyle(decoration: TextDecoration.none),
          onPressed: () {},
        ),
      ),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('See all')));
    await tester.pump();

    expect(_labelStyle(tester).decoration, TextDecoration.underline);
  });

  testWidgets('StreamInlineLink draws a disabled label in the disabled color whatever its text style', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamInlineLink(
          label: const Text('See all'),
          textStyle: const TextStyle(color: Color(0xFFFF0000)),
        ),
      ),
    );

    expect(_labelStyle(tester).color, _colorSchemeOf(tester).textDisabled);
  });

  testWidgets('StreamInlineLink drops the hover underline when it moves away with a new focus node', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    Widget link(FocusNode focusNode, AlignmentGeometry alignment) {
      return MaterialApp(
        theme: ThemeData(extensions: [StreamTheme()]),
        home: Scaffold(
          body: Align(
            alignment: alignment,
            child: StreamInlineLink(label: const Text('See all'), focusNode: focusNode, onPressed: () {}),
          ),
        ),
      );
    }

    await tester.pumpWidget(link(first, AlignmentDirectional.topStart));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('See all')));
    await tester.pump();

    await tester.pumpWidget(link(second, AlignmentDirectional.bottomEnd));
    await tester.pump();

    expect(_labelStyle(tester).decoration, TextDecoration.none);
  });

  testWidgets('StreamComponentFactory replaces the default inline link', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamComponentFactory(
          builders: StreamComponentBuilders(inlineLink: (context, props) => const Text('custom')),
          child: StreamInlineLink(label: const Text('See all'), onPressed: () {}),
        ),
      ),
    );

    expect(find.text('custom'), findsOneWidget);
    expect(find.byType(DefaultStreamInlineLink), findsNothing);
  });
}

TextStyle _labelStyle(WidgetTester tester) {
  return DefaultTextStyle.of(tester.element(find.text('See all'))).style;
}

StreamColorScheme _colorSchemeOf(WidgetTester tester) {
  return StreamTheme.of(tester.element(find.byType(StreamInlineLink))).colorScheme;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: Scaffold(body: Center(child: child)),
  );
}
