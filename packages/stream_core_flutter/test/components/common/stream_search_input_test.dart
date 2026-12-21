import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamSearchInput asks to search while empty', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput()));

    expect(find.text('Search'), findsOneWidget);
  });

  testWidgets('StreamSearchInput shows the hint text it is given', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput(hintText: 'Search channels')));

    expect(find.text('Search channels'), findsOneWidget);
  });

  testWidgets('StreamSearchInput shows a search icon', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput()));

    expect(find.byIcon(_iconsOf(tester).search), findsOneWidget);
  });

  testWidgets('StreamSearchInput has no clear button while empty', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput()));

    expect(find.byIcon(_iconsOf(tester).xCircle), findsNothing);
  });

  testWidgets('StreamSearchInput shows a clear button once there is text', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput()));

    await tester.enterText(find.byType(TextField), 'mateo');
    await tester.pump();

    expect(find.byIcon(_iconsOf(tester).xCircle), findsOneWidget);
  });

  testWidgets('StreamSearchInput clears the text with the clear button', (tester) async {
    final controller = TextEditingController(text: 'mateo');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(StreamSearchInput(controller: controller)));

    await tester.tap(find.byIcon(_iconsOf(tester).xCircle));
    await tester.pump();

    expect(controller.text, isEmpty);
  });

  testWidgets('StreamSearchInput reports the cleared text to onChanged', (tester) async {
    final changes = <String>[];
    final controller = TextEditingController(text: 'mateo');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(StreamSearchInput(controller: controller, onChanged: changes.add)));

    await tester.tap(find.byIcon(_iconsOf(tester).xCircle));

    expect(changes, ['']);
  });

  testWidgets('StreamSearchInput reports typed text to onChanged', (tester) async {
    final changes = <String>[];
    await tester.pumpWidget(_wrap(StreamSearchInput(onChanged: changes.add)));

    await tester.enterText(find.byType(TextField), 'mateo');

    expect(changes, ['mateo']);
  });

  testWidgets('StreamSearchInput has no clear button while disabled', (tester) async {
    final controller = TextEditingController(text: 'mateo');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(StreamSearchInput(controller: controller, enabled: false)));

    expect(find.byIcon(_iconsOf(tester).xCircle), findsNothing);
  });

  testWidgets('StreamSearchInput has no clear button while read-only', (tester) async {
    final controller = TextEditingController(text: 'mateo');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_wrap(StreamSearchInput(controller: controller, readOnly: true)));

    expect(find.byIcon(_iconsOf(tester).xCircle), findsNothing);
  });

  testWidgets('StreamSearchInput calls onTap when a read-only input is tapped', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(_wrap(StreamSearchInput(readOnly: true, onTap: () => tapped++)));

    await tester.tap(find.byType(TextField));

    expect(tapped, 1);
  });

  testWidgets('StreamSearchInput keeps its height when the clear button appears', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput()));
    final emptyHeight = tester.getSize(find.byType(StreamSearchInput)).height;

    await tester.enterText(find.byType(TextField), 'mateo');
    await tester.pump();

    expect(tester.getSize(find.byType(StreamSearchInput)).height, emptyHeight);
  });

  testWidgets('StreamSearchInput puts the clear button at the end edge over a custom end padding', (tester) async {
    final controller = TextEditingController(text: 'mateo');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 284,
          child: StreamSearchInput(
            controller: controller,
            style: const StreamTextInputStyle(contentPadding: EdgeInsets.symmetric(horizontal: 24)),
          ),
        ),
      ),
    );

    final field = tester.getRect(find.byType(StreamSearchInput));
    final clearButton = tester.getRect(find.byType(StreamButton));
    expect(clearButton.right, field.right);
  });

  testWidgets('StreamSearchInput uses the style of its theme', (tester) async {
    const fillColor = Color(0xFF123456);
    await tester.pumpWidget(
      _wrap(
        StreamSearchInputTheme(
          data: const StreamSearchInputThemeData(style: StreamTextInputStyle(fillColor: fillColor)),
          child: StreamSearchInput(),
        ),
      ),
    );

    final input = tester.widget<StreamTextInput>(find.byType(StreamTextInput));
    expect(input.props.style?.fillColor, fillColor);
  });

  testWidgets('StreamSearchInput clears its own text with the clear button', (tester) async {
    await tester.pumpWidget(_wrap(StreamSearchInput()));
    await tester.enterText(find.byType(TextField), 'mateo');
    await tester.pump();

    await tester.tap(find.byIcon(_iconsOf(tester).xCircle));
    await tester.pump();

    expect(find.text('mateo'), findsNothing);
  });

  testWidgets('StreamSearchInput keeps the focus on the field after clearing', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(_wrap(StreamSearchInput(focusNode: focusNode)));
    await tester.enterText(find.byType(TextField), 'mateo');
    await tester.pump();

    await tester.tap(find.byIcon(_iconsOf(tester).xCircle), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(focusNode.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.all());

  testWidgets('StreamSearchInput mirrors the search icon and clear button in RTL', (tester) async {
    final controller = TextEditingController(text: 'mateo');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _wrap(
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(width: 284, child: StreamSearchInput(controller: controller)),
        ),
      ),
    );

    final field = tester.getRect(find.byType(StreamSearchInput));
    final clearButton = tester.getRect(find.byType(StreamButton));
    expect(clearButton.left, field.left);
    expect(tester.getCenter(find.byIcon(_iconsOf(tester).search)).dx, greaterThan(field.center.dx));
  });

  testWidgets('StreamComponentFactory replaces the default search input', (tester) async {
    await tester.pumpWidget(
      _wrap(
        StreamComponentFactory(
          builders: StreamComponentBuilders(searchInput: (context, props) => const Text('custom')),
          child: StreamSearchInput(),
        ),
      ),
    );

    expect(find.text('custom'), findsOneWidget);
    expect(find.byType(DefaultStreamSearchInput), findsNothing);
  });
}

StreamIcons _iconsOf(WidgetTester tester) {
  return StreamTheme.of(tester.element(find.byType(StreamSearchInput))).icons;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: Scaffold(body: Center(child: child)),
  );
}
