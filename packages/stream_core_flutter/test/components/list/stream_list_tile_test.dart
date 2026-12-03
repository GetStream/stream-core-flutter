import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('is 48 tall with a single-line title', (tester) async {
    await tester.pumpWidget(_app(StreamListTile(title: const Text('Title'))));

    expect(tester.getSize(find.byType(StreamListTile)).height, 48);
  });

  testWidgets('puts 12 between leading and title, and between description and trailing', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTile(
          leading: const SizedBox.square(key: Key('leading'), dimension: 20),
          title: const Text('Title'),
          description: const SizedBox(key: Key('description'), width: 40, height: 20),
          trailing: const SizedBox.square(key: Key('trailing'), dimension: 20),
        ),
      ),
    );

    final leading = tester.getRect(find.byKey(const Key('leading')));
    final title = tester.getRect(find.text('Title'));
    final description = tester.getRect(find.byKey(const Key('description')));
    final trailing = tester.getRect(find.byKey(const Key('trailing')));
    expect(title.left - leading.right, 12);
    expect(trailing.left - description.right, 12);
  });

  testWidgets('puts 2 between title and subtitle', (tester) async {
    await tester.pumpWidget(
      _app(StreamListTile(title: const Text('Title'), subtitle: const Text('Subtitle'))),
    );

    final title = tester.getRect(find.text('Title'));
    final subtitle = tester.getRect(find.text('Subtitle'));
    expect(subtitle.top - title.bottom, 2);
  });

  testWidgets('draws leading and trailing icons at 20', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTile(
          leading: const Icon(Icons.person, key: Key('leading')),
          title: const Text('Title'),
          trailing: const Icon(Icons.chevron_right, key: Key('trailing')),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('leading'))), const Size.square(20));
    expect(tester.getSize(find.byKey(const Key('trailing'))), const Size.square(20));
  });

  testWidgets('styles the description with the caption style', (tester) async {
    late StreamTextTheme textTheme;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            textTheme = context.streamTextTheme;
            return StreamListTile(title: const Text('Title'), description: const Text('Description'));
          },
        ),
      ),
    );

    final style = DefaultTextStyle.of(tester.element(find.text('Description'))).style;
    expect(style.fontSize, textTheme.captionDefault.fontSize);
    expect(style.fontWeight, textTheme.captionDefault.fontWeight);
  });

  testWidgets('takes its spacing from the theme', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTileTheme(
          data: const StreamListTileThemeData(spacing: 4),
          child: StreamListTile(
            leading: const SizedBox.square(key: Key('leading'), dimension: 20),
            title: const Text('Title'),
          ),
        ),
      ),
    );

    final leading = tester.getRect(find.byKey(const Key('leading')));
    final title = tester.getRect(find.text('Title'));
    expect(title.left - leading.right, 4);
  });

  testWidgets('takes its icon size from the theme', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTileTheme(
          data: const StreamListTileThemeData(iconSize: 16),
          child: StreamListTile(
            leading: const Icon(Icons.person, key: Key('leading')),
            title: const Text('Title'),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('leading'))), const Size.square(16));
  });

  testWidgets('takes its minimum height from the theme, inside the padding', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTileTheme(
          data: const StreamListTileThemeData(minTileHeight: 24),
          child: StreamListTile(title: const Text('Title')),
        ),
      ),
    );

    expect(tester.getSize(find.byType(StreamListTile)).height, 40);
  });

  testWidgets('is as tall as its minimum height when its padding has no vertical part', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTileTheme(
          data: const StreamListTileThemeData(minTileHeight: 48),
          child: StreamListTile(
            title: const Text('Title'),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(StreamListTile)).height, 48);
  });

  testWidgets('leaves icons outside leading and trailing at their own size', (tester) async {
    await tester.pumpWidget(
      _app(
        StreamListTile(
          title: const Text('Title'),
          description: const Icon(Icons.star, key: Key('description')),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('description'))), const Size.square(24));
  });
}

Widget _app(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 360, child: child),
      ),
    ),
  );
}
