import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

const _longMessage =
    'Your message could not be sent because the connection was lost. '
    'It will be sent automatically when you are back online.';

void main() {
  testWidgets('StreamSnackbar keeps the message on one line by default', (tester) async {
    await _pumpSnackbar(tester, StreamSnackbar(message: const Text(_longMessage)));

    final paragraph = _paragraphOf(tester);
    expect(paragraph.maxLines, 1);
    expect(paragraph.didExceedMaxLines, isTrue);
  });

  testWidgets('StreamSnackbar wraps the message instead of ellipsizing it when maxLines allows', (tester) async {
    await _pumpSnackbar(tester, StreamSnackbar(message: const Text(_longMessage), maxLines: 20));

    expect(_paragraphOf(tester).didExceedMaxLines, isFalse);
  });

  testWidgets('StreamSnackbar uses the theme maxLines when the snackbar sets none', (tester) async {
    await _pumpSnackbar(
      tester,
      StreamSnackbar(message: const Text(_longMessage)),
      style: const StreamSnackbarStyle(maxLines: 2),
    );

    expect(_paragraphOf(tester).maxLines, 2);
  });

  testWidgets('StreamSnackbar prefers its own maxLines over the theme', (tester) async {
    await _pumpSnackbar(
      tester,
      StreamSnackbar(message: const Text(_longMessage), maxLines: 4),
      style: const StreamSnackbarStyle(maxLines: 2),
    );

    expect(_paragraphOf(tester).maxLines, 4);
  });

  testWidgets('StreamSnackbar grows past its minimum height when the message wraps', (tester) async {
    await _pumpSnackbar(tester, StreamSnackbar(message: const Text(_longMessage), maxLines: 3));

    expect(tester.getSize(_findPill()).height, greaterThan(48));
  });

  testWidgets('StreamSnackbar keeps its minimum height for a one-line message', (tester) async {
    await _pumpSnackbar(
      tester,
      StreamSnackbar(
        message: const Text('Saved'),
        maxLines: 3,
        action: StreamSnackbarAction(label: const Text('Undo'), onPressed: () {}),
      ),
    );

    expect(tester.getSize(_findPill()).height, 48);
  });
}

Future<void> _pumpSnackbar(
  WidgetTester tester,
  StreamSnackbar snackbar, {
  StreamSnackbarStyle? style,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(
        extensions: [
          StreamTheme.light().copyWith(snackbarTheme: StreamSnackbarThemeData(style: style)),
        ],
      ),
      home: Center(child: SizedBox(width: 300, child: snackbar)),
    ),
  );
}

Finder _findPill() => find.descendant(of: find.byType(DefaultStreamSnackbar), matching: find.byType(Material)).first;

RenderParagraph _paragraphOf(WidgetTester tester) => tester.renderObject<RenderParagraph>(find.text(_longMessage));
