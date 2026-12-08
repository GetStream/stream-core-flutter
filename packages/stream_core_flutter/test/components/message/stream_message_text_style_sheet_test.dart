import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/chat.dart';

void main() {
  testWidgets('StreamMessageText shares one style sheet between messages with the same styles', (tester) async {
    await _pumpMessageTexts(tester, [StreamMessageText('First'), StreamMessageText('Second')]);

    final [first, second] = _styleSheetsOf(tester);
    expect(identical(first, second), isTrue);
  });

  testWidgets('StreamMessageText builds a separate style sheet for a different text style', (tester) async {
    final red = StreamMessageTextStyle(textColor: StreamMessageLayoutProperty.all(Colors.red));

    await _pumpMessageTexts(tester, [StreamMessageText('Plain'), StreamMessageText('Red', style: red)]);

    final [plainSheet, redSheet] = _styleSheetsOf(tester);
    expect(identical(plainSheet, redSheet), isFalse);
    expect(redSheet.p?.color, Colors.red);
  });

  testWidgets("StreamMessageText keeps each message's style sheet override separate", (tester) async {
    await _pumpMessageTexts(tester, [
      StreamMessageText('Visible', styleSheet: MarkdownStyleSheet(tableScrollbarThumbVisibility: true)),
      StreamMessageText('Hidden', styleSheet: MarkdownStyleSheet(tableScrollbarThumbVisibility: false)),
    ]);

    final [visible, hidden] = _styleSheetsOf(tester);
    expect(visible.tableScrollbarThumbVisibility, isTrue);
    expect(hidden.tableScrollbarThumbVisibility, isFalse);
  });

  testWidgets('StreamMessageText rebuilds its style sheet from a new theme', (tester) async {
    const headline = TextStyle(fontSize: 40);
    final theme = ThemeData(extensions: [StreamTheme()]);

    await _pumpMessageTexts(tester, [StreamMessageText('Hello')], theme: theme);
    final [before] = _styleSheetsOf(tester);
    expect(before.h1?.fontSize, isNot(headline.fontSize));

    await _pumpMessageTexts(
      tester,
      [StreamMessageText('Hello')],
      theme: theme.copyWith(textTheme: theme.textTheme.copyWith(headlineSmall: headline)),
    );

    final [after] = _styleSheetsOf(tester);
    expect(after.h1?.fontSize, headline.fontSize);
  });

  testWidgets('StreamMessageText carries the theme into the style sheet', (tester) async {
    const headline = TextStyle(fontSize: 40);
    const title = TextStyle(fontSize: 30);
    final base = ThemeData(extensions: [StreamTheme()]);
    final theme = base.copyWith(
      cardColor: Colors.orange,
      dividerColor: Colors.purple,
      textTheme: base.textTheme.copyWith(headlineSmall: headline, titleLarge: title),
    );

    await _pumpMessageTexts(tester, [StreamMessageText('Hello')], theme: theme);

    final [sheet] = _styleSheetsOf(tester);
    expect(sheet.h1?.fontSize, headline.fontSize);
    expect(sheet.h2?.fontSize, title.fontSize);
    expect((sheet.codeblockDecoration as BoxDecoration?)?.color, Colors.orange);
    expect(
      ((sheet.horizontalRuleDecoration as BoxDecoration?)?.border as Border?)?.top.color,
      Colors.purple,
    );
  });

  testWidgets('StreamMessageText shows the selection toolbar for selectable text', (tester) async {
    await _pumpMessageTexts(tester, [StreamMessageText('Select me', selectable: true)]);

    await tester.longPress(find.byType(MarkdownBody));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Copy'), findsOneWidget);
  });

  testWidgets('StreamMessageText colours the selection handles with the app theme', (tester) async {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00FF00)),
      platform: TargetPlatform.android,
      extensions: [StreamTheme()],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(body: StreamMessageText('Select me please', selectable: true)),
      ),
    );
    await tester.longPress(find.byType(MarkdownBody));
    await tester.pumpAndSettle();

    final handleColors = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .where((painter) => '${painter.runtimeType}'.contains('Handle'))
        .map((painter) => (painter! as dynamic).color as Color)
        .toSet();
    expect(handleColors, {theme.colorScheme.primary});
  });

  testWidgets('StreamMessageText keeps the ambient icon theme', (tester) async {
    const iconColor = Color(0xFFFF0000);
    Color? seen;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [StreamTheme()]),
        home: Scaffold(
          body: IconTheme(
            data: const IconThemeData(color: iconColor),
            child: StreamMessageText(
              '![image](https://example.com/a.png)',
              showImage: (_) => true,
              imageBuilder: (uri, title, alt) => Builder(
                builder: (context) {
                  seen = IconTheme.of(context).color;
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(seen, iconColor);
  });
}

Future<void> _pumpMessageTexts(WidgetTester tester, List<Widget> children, {ThemeData? theme}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Theme(
        data: theme ?? ThemeData(extensions: [StreamTheme()]),
        child: StreamMessageLayout(
          data: const StreamMessageLayoutData(),
          child: Column(children: children),
        ),
      ),
    ),
  );
}

List<MarkdownStyleSheet> _styleSheetsOf(WidgetTester tester) {
  return [
    for (final body in tester.widgetList<MarkdownBody>(find.byType(MarkdownBody))) body.styleSheet!,
  ];
}
