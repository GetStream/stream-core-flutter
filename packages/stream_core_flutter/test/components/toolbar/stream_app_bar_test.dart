import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stream_core_flutter/core.dart';

Widget _withStreamTheme(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: [StreamTheme()]),
    home: child,
  );
}

void main() {
  group('StreamAppBar auto-implied leading', () {
    testWidgets('does nothing when route cannot pop', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(Scaffold(appBar: StreamAppBar(title: const Text('Title')))),
      );

      // Root route of MaterialApp — canPop() is false, so no back button.
      expect(find.byType(StreamButton), findsNothing);
    });

    testWidgets('inserts arrow-left on a regular pushed route on Android', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await tester.pumpWidget(_withStreamTheme(const _LauncherScreen()));
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(StreamButton), findsOneWidget);
        expect(find.byIcon(StreamIconData.arrowLeft), findsOneWidget);
        expect(find.byIcon(StreamIconData.chevronLeft), findsNothing);
        expect(find.byIcon(StreamIconData.xmark), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('inserts back chevron on a regular pushed route on iOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        await tester.pumpWidget(_withStreamTheme(const _LauncherScreen()));
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(StreamButton), findsOneWidget);
        expect(find.byIcon(StreamIconData.chevronLeft), findsOneWidget);
        expect(find.byIcon(StreamIconData.arrowLeft), findsNothing);
        expect(find.byIcon(StreamIconData.xmark), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('inserts cross icon on a fullscreen dialog', (tester) async {
      await tester.pumpWidget(_withStreamTheme(const _LauncherScreen(fullscreenDialog: true)));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(StreamButton), findsOneWidget);
      expect(find.byIcon(StreamIconData.xmark), findsOneWidget);
      expect(find.byIcon(StreamIconData.chevronLeft), findsNothing);
    });

    testWidgets('caller-provided leading suppresses the default', (tester) async {
      await tester.pumpWidget(_withStreamTheme(const _LauncherScreen(customLeading: true)));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // One, not two — the caller's widget replaces the default.
      expect(find.byKey(const ValueKey('custom-leading')), findsOneWidget);
      expect(find.byType(StreamButton), findsNothing);
    });

    testWidgets('automaticallyImplyLeading: false suppresses the default', (tester) async {
      await tester.pumpWidget(_withStreamTheme(const _LauncherScreen(implyLeading: false)));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(StreamButton), findsNothing);
    });
  });

  group('StreamAppBar floating', () {
    testWidgets('floating: false uses solid background and bottom border', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          Scaffold(
            appBar: StreamAppBar(
              automaticallyImplyLeading: false,
              title: const Text('Title'),
            ),
          ),
        ),
      );

      final decoratedBox = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(StreamAppBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.color, isNotNull);
      expect(decoration.gradient, isNull);
      expect(decoration.border, isNotNull);
    });

    testWidgets('floating: true uses gradient and no bottom border', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          Scaffold(
            body: StreamAppBar(
              automaticallyImplyLeading: false,
              primary: false,
              style: const StreamAppBarStyle(surfaceStyle: StreamSurfaceStyle.floating),
              title: const Text('Title'),
            ),
          ),
        ),
      );

      final decoratedBox = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(StreamAppBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.color, isNull);
      expect(decoration.gradient, isA<LinearGradient>());
      expect(decoration.border, isNull);
    });

    testWidgets('floating: true uses outline button type for auto-implied leading', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          const _LauncherScreen(appBarStyle: StreamAppBarStyle(surfaceStyle: StreamSurfaceStyle.floating)),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final button = tester.widget<StreamButton>(find.byType(StreamButton));
      expect(button.props.type, equals(StreamButtonType.outline));
    });

    testWidgets('floating: false uses ghost button type for auto-implied leading', (tester) async {
      await tester.pumpWidget(_withStreamTheme(const _LauncherScreen()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final button = tester.widget<StreamButton>(find.byType(StreamButton));
      expect(button.props.type, equals(StreamButtonType.ghost));
    });
  });

  group('StreamAppBar slot behaviour', () {
    // A slot resolves its behaviour from the ambient StreamToolbarScope — the
    // value downstream SDKs read to drive floating-aware slots. The bar
    // publishes its resolved behaviour so a `style` handed only to the bar
    // still reaches its slots.
    StreamSurfaceStyle? captured;

    Widget probe() {
      return Builder(
        builder: (context) {
          captured = StreamToolbarScope.of(context);
          return const SizedBox.shrink();
        },
      );
    }

    tearDown(() => captured = null);

    testWidgets('slot resolves floating when style is passed to the bar', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          Scaffold(
            body: StreamAppBar(
              automaticallyImplyLeading: false,
              primary: false,
              style: const StreamAppBarStyle(surfaceStyle: StreamSurfaceStyle.floating),
              title: const Text('Title'),
              trailing: probe(),
            ),
          ),
        ),
      );

      expect(captured, StreamSurfaceStyle.floating);
    });

    testWidgets('slot resolves regular by default', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          Scaffold(
            appBar: StreamAppBar(
              automaticallyImplyLeading: false,
              title: const Text('Title'),
              trailing: probe(),
            ),
          ),
        ),
      );

      expect(captured, StreamSurfaceStyle.regular);
    });

    testWidgets('slot resolves floating from the ambient app style', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: [StreamTheme(surfaceStyle: StreamSurfaceStyle.floating)]),
          home: Scaffold(
            body: StreamAppBar(
              automaticallyImplyLeading: false,
              primary: false,
              title: const Text('Title'),
              trailing: probe(),
            ),
          ),
        ),
      );

      expect(captured, StreamSurfaceStyle.floating);
    });

    testWidgets('slot resolves floating from an ambient app bar theme', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          StreamAppBarTheme(
            data: const StreamAppBarThemeData(
              style: StreamAppBarStyle(surfaceStyle: StreamSurfaceStyle.floating),
            ),
            child: Scaffold(
              body: StreamAppBar(
                automaticallyImplyLeading: false,
                primary: false,
                title: const Text('Title'),
                trailing: probe(),
              ),
            ),
          ),
        ),
      );

      expect(captured, StreamSurfaceStyle.floating);
    });

    testWidgets('bar style overrides the ambient app bar theme for slots', (tester) async {
      await tester.pumpWidget(
        _withStreamTheme(
          StreamAppBarTheme(
            data: const StreamAppBarThemeData(
              style: StreamAppBarStyle(surfaceStyle: StreamSurfaceStyle.floating),
            ),
            child: Scaffold(
              appBar: StreamAppBar(
                automaticallyImplyLeading: false,
                style: const StreamAppBarStyle(surfaceStyle: StreamSurfaceStyle.regular),
                title: const Text('Title'),
                trailing: probe(),
              ),
            ),
          ),
        ),
      );

      expect(captured, StreamSurfaceStyle.regular);
    });
  });

  group('StreamAppBar semantics', () {
    testWidgets('auto-implied back button carries the localized Back tooltip', (tester) async {
      await tester.pumpWidget(_withStreamTheme(const _LauncherScreen()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Back'), findsOneWidget);
    });

    testWidgets('auto-implied close button carries the localized Close tooltip', (tester) async {
      await tester.pumpWidget(_withStreamTheme(const _LauncherScreen(fullscreenDialog: true)));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Close'), findsOneWidget);
    });

    testWidgets('title names the route on Android', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _withStreamTheme(
            Scaffold(
              appBar: StreamAppBar(
                automaticallyImplyLeading: false,
                title: const Text('Title'),
              ),
            ),
          ),
        );

        expect(
          tester.getSemantics(find.text('Title')),
          matchesSemantics(label: 'Title', isHeader: true, namesRoute: true),
        );
      } finally {
        handle.dispose();
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('title does not name the route on iOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          _withStreamTheme(
            Scaffold(
              appBar: StreamAppBar(
                automaticallyImplyLeading: false,
                title: const Text('Title'),
              ),
            ),
          ),
        );

        // isHeader is set but namesRoute is not — iOS-style platforms
        // don't expect a route name announcement on entry.
        final data = tester.getSemantics(find.text('Title')).getSemanticsData();
        expect(data.flagsCollection.isHeader, isTrue);
        expect(data.flagsCollection.namesRoute, isFalse);
      } finally {
        handle.dispose();
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('excludeHeaderSemantics omits the heading role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _withStreamTheme(
          Scaffold(
            appBar: StreamAppBar(
              automaticallyImplyLeading: false,
              title: const Text('Title'),
              excludeHeaderSemantics: true,
            ),
          ),
        ),
      );

      final data = tester.getSemantics(find.text('Title')).getSemanticsData();
      expect(data.flagsCollection.isHeader, isFalse);
      expect(data.flagsCollection.namesRoute, isFalse);

      handle.dispose();
    });

    testWidgets('title and subtitle resolve to a single merged semantic node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _withStreamTheme(
          Scaffold(
            appBar: StreamAppBar(
              automaticallyImplyLeading: false,
              title: const Text('John Doe'),
              subtitle: const Text('Online'),
            ),
          ),
        ),
      );

      // Both Text widgets project into the same merged node because
      // MergeSemantics flattens the title + subtitle column.
      final titleNode = tester.getSemantics(find.text('John Doe'));
      final subtitleNode = tester.getSemantics(find.text('Online'));
      expect(identical(titleNode, subtitleNode), isTrue);
      expect(titleNode.label, equals('John Doe\nOnline'));

      handle.dispose();
    });
  });

  group('StreamAppBar style precedence', () {
    testWidgets(
      'props.style > theme.style > token defaults (three-level merge)',
      (tester) async {
        const propsPadding = EdgeInsets.all(7);
        const themeTitleStyle = TextStyle(fontSize: 18, color: Color(0xFF112233));

        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(extensions: [StreamTheme()]),
            home: StreamAppBarTheme(
              data: const StreamAppBarThemeData(
                style: StreamAppBarStyle(titleTextStyle: themeTitleStyle),
              ),
              child: Scaffold(
                appBar: StreamAppBar(
                  automaticallyImplyLeading: false,
                  title: const Text('Title'),
                  subtitle: const Text('Subtitle'),
                  style: const StreamAppBarStyle(padding: propsPadding),
                ),
              ),
            ),
          ),
        );

        // Props win for padding (the bar passes its resolved padding through
        // to the [StreamToolbar]'s `padding` property).
        final toolbar = tester.widget<StreamToolbar>(
          find.descendant(
            of: find.byType(StreamAppBar),
            matching: find.byType(StreamToolbar),
          ),
        );
        expect(toolbar.padding, equals(propsPadding));

        // Theme wins for titleTextStyle (props didn't set it).
        final titleStyle = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Title'),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style;
        expect(titleStyle.fontSize, equals(themeTitleStyle.fontSize));
        expect(titleStyle.color, equals(themeTitleStyle.color));

        // Subtitle falls through to defaults (neither props nor theme set it).
        final subtitleStyle = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Subtitle'),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style;
        expect(subtitleStyle.fontSize, isNotNull);
        expect(subtitleStyle.fontSize, greaterThan(0));
      },
    );
  });

  testWidgets('StreamAppBar title and subtitle fit at a text scale of 3', (tester) async {
    await tester.pumpWidget(
      _withStreamTheme(
        MediaQuery.withClampedTextScaling(
          minScaleFactor: 3,
          child: Scaffold(
            appBar: StreamAppBar(title: const Text('Title'), subtitle: const Text('Subtitle')),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('StreamAppBar title grows to 1.34 times its size', (tester) async {
    Future<double> titleHeight(double scale) async {
      await tester.pumpWidget(
        _withStreamTheme(
          MediaQuery.withClampedTextScaling(
            minScaleFactor: scale,
            maxScaleFactor: scale,
            child: Scaffold(appBar: StreamAppBar(title: const Text('Title'))),
          ),
        ),
      );
      return tester.getSize(find.text('Title')).height;
    }

    final regular = await titleHeight(1);
    final largest = await titleHeight(3);

    // Line heights are rounded to whole pixels.
    expect(largest, closeTo(regular * 1.34, 1));
  });

  testWidgets('StreamAppBar keeps a long title and subtitle on one line each', (tester) async {
    await tester.pumpWidget(
      _withStreamTheme(
        Scaffold(
          appBar: StreamAppBar(title: Text('Title ' * 40), subtitle: Text('Subtitle ' * 40)),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('StreamAppBar ends a long title in an ellipsis', (tester) async {
    final title = Text('Title ' * 40);
    await tester.pumpWidget(_withStreamTheme(Scaffold(appBar: StreamAppBar(title: title))));

    final text = tester.widget<RichText>(
      find.descendant(of: find.byWidget(title), matching: find.byType(RichText)),
    );
    expect(text.overflow, TextOverflow.ellipsis);
  });

  testWidgets('StreamAppBar title uses its own maxLines', (tester) async {
    Future<double> titleHeight({int? maxLines}) async {
      final title = Text('Title ' * 40, maxLines: maxLines);
      await tester.pumpWidget(_withStreamTheme(Scaffold(appBar: StreamAppBar(title: title))));
      return tester.getSize(find.byWidget(title)).height;
    }

    expect(await titleHeight(maxLines: 2), await titleHeight() * 2);
  });
}

class _LauncherScreen extends StatelessWidget {
  const _LauncherScreen({
    this.customLeading = false,
    this.implyLeading = true,
    this.fullscreenDialog = false,
    this.appBarStyle,
  });

  final bool customLeading;
  final bool implyLeading;
  final bool fullscreenDialog;
  final StreamAppBarStyle? appBarStyle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  fullscreenDialog: fullscreenDialog,
                  builder: (_) => Scaffold(
                    appBar: StreamAppBar(
                      automaticallyImplyLeading: implyLeading,
                      style: appBarStyle,
                      leading: customLeading
                          ? const SizedBox(key: ValueKey('custom-leading'), width: 40, height: 40)
                          : null,
                      title: const Text('Pushed'),
                    ),
                  ),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }
}
