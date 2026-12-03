import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamScaffold nested in another StreamScaffold leaves the snackbar to the outer one', (tester) async {
    final outerBottomKey = GlobalKey();
    final bodyKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: StreamScaffold(
          body: SizedBox.expand(key: bodyKey),
          bottom: const SizedBox(height: _kBarHeight),
        ),
        bottom: SizedBox(key: outerBottomKey, height: _kBarHeight),
      ),
    );
    await _showSnackbar(tester, bodyKey);

    expect(_paintedCopies(tester), 1);
    expect(_snackbarRect(tester).bottom, _rectOf(tester, outerBottomKey).top - _kMargin);
  });

  testWidgets('StreamScaffold shows the snackbars of a popup in its bottom above its bottom accessory', (tester) async {
    final popupKey = GlobalKey();
    final accessoryKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottomAccessory: SizedBox(key: accessoryKey, height: _kBarHeight),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_paintedCopies(tester), 1);
    expect(_snackbarRect(tester).bottom, _rectOf(tester, accessoryKey).top - _kMargin);
  });

  testWidgets('StreamScaffold shows the snackbars of a popup in its body above its bottom', (tester) async {
    final popupKey = GlobalKey();
    final bottomKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: Center(
          child: StreamSnackbarPopup(
            child: SizedBox(key: popupKey, height: _kBarHeight),
          ),
        ),
        bottom: SizedBox(key: bottomKey, height: _kBarHeight),
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_snackbarRect(tester).bottom, _rectOf(tester, bottomKey).top - _kMargin);
  });

  testWidgets('StreamScaffold leaves the snackbars of a popup under another messenger to the popup', (tester) async {
    final outerMessenger = StreamSnackbarMessenger();
    addTearDown(outerMessenger.dispose);
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: StreamSnackbarPopup.withState(
          messenger: outerMessenger,
          child: Center(
            child: StreamSnackbarPopup(
              child: SizedBox(key: popupKey, height: _kBarHeight),
            ),
          ),
        ),
        bottom: const SizedBox(height: _kBarHeight),
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_snackbarRect(tester).bottom, _rectOf(tester, popupKey).top - _kMargin);
  });

  testWidgets('StreamScaffold shows the snackbars of an under popup below its app bar', (tester) async {
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        appBar: const PreferredSize(preferredSize: Size.fromHeight(_kBarHeight), child: SizedBox.expand()),
        body: Center(
          child: StreamSnackbarPopup(
            placement: StreamSnackbarPopupPlacement.under,
            child: SizedBox(key: popupKey, height: _kBarHeight),
          ),
        ),
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_snackbarRect(tester).top, _kBarHeight + _kMargin);
  });

  testWidgets('StreamScaffold shows the snackbars of an under popup below its floating app bar', (tester) async {
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        appBarSurfaceStyle: StreamSurfaceStyle.floating,
        appBar: const PreferredSize(preferredSize: Size.fromHeight(_kBarHeight), child: SizedBox.expand()),
        body: Center(
          child: StreamSnackbarPopup(
            placement: StreamSnackbarPopupPlacement.under,
            child: SizedBox(key: popupKey, height: _kBarHeight),
          ),
        ),
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_snackbarRect(tester).top, _kBarHeight + _kMargin);
  });

  testWidgets('StreamScaffold moves a popup to the edge its new placement names', (tester) async {
    final popupKey = GlobalKey();

    Widget buildScaffold(StreamSnackbarPopupPlacement placement) {
      return StreamScaffold(
        appBar: const PreferredSize(preferredSize: Size.fromHeight(_kBarHeight), child: SizedBox.expand()),
        body: Center(
          child: StreamSnackbarPopup(
            placement: placement,
            child: SizedBox(key: popupKey, height: _kBarHeight),
          ),
        ),
      );
    }

    await _pumpApp(tester, home: buildScaffold(StreamSnackbarPopupPlacement.over));
    await _pumpApp(tester, home: buildScaffold(StreamSnackbarPopupPlacement.under));
    await _showSnackbar(tester, popupKey);

    expect(_snackbarRect(tester).top, _kBarHeight + _kMargin);
  });

  testWidgets('StreamScaffold leaves the snackbars of a popup in its app bar to the popup', (tester) async {
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(_kBarHeight),
          child: Align(
            alignment: Alignment.topCenter,
            child: StreamSnackbarPopup(
              placement: StreamSnackbarPopupPlacement.under,
              child: SizedBox(key: popupKey, width: 100, height: _kBarHeight / 2),
            ),
          ),
        ),
        body: const SizedBox.expand(),
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_snackbarRect(tester).top, _rectOf(tester, popupKey).bottom + _kMargin);
  });

  testWidgets('StreamScaffold shows the snackbars of a popup only in the scaffold it sits in', (tester) async {
    final popupKey = GlobalKey();
    final leftKey = GlobalKey();

    await _pumpApp(
      tester,
      home: Row(
        children: [
          Expanded(
            child: StreamScaffold(
              key: leftKey,
              body: const SizedBox.expand(),
              bottom: StreamSnackbarPopup(
                child: SizedBox(key: popupKey, height: _kBarHeight),
              ),
            ),
          ),
          const Expanded(child: StreamScaffold(body: SizedBox.expand())),
        ],
      ),
    );
    await _showSnackbar(tester, popupKey);

    expect(_paintedCopies(tester), 1);
    expect(_rectOf(tester, leftKey).contains(_snackbarRect(tester).center), isTrue);
  });

  testWidgets("StreamScaffold gives a popup inside it a messenger apart from the scope's", (tester) async {
    final scopeMessenger = StreamSnackbarMessenger();
    addTearDown(scopeMessenger.dispose);
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      messenger: scopeMessenger,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );

    expect(StreamSnackbarMessenger.of(popupKey.currentContext!), isNot(scopeMessenger));
  });

  testWidgets("StreamScaffold shows a popup's snackbar over an older scope snackbar", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    StreamSnackbarMessenger.of(bodyKey.currentContext!).show(StreamSnackbar(message: const Text('Page')));
    await tester.pumpAndSettle();
    StreamSnackbarMessenger.of(popupKey.currentContext!).show(StreamSnackbar(message: const Text('Composer')));
    await tester.pumpAndSettle();

    expect(_paintedCopies(tester, 'Composer'), 1);
    expect(_paintedCopies(tester, 'Page'), 0);
  });

  testWidgets("StreamScaffold shows a scope snackbar over an older popup's snackbar", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    await tester.pumpAndSettle();
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    await tester.pumpAndSettle();

    expect(_paintedCopies(tester, 'Page'), 1);
    expect(_paintedCopies(tester, 'Composer'), 0);
  });

  testWidgets("StreamScaffold removes a popup's snackbar once a scope's newer one shows", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    StreamSnackbarClosedReason? composerClosedReason;
    final composer = popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    unawaited(composer.closed.then((reason) => composerClosedReason = reason));
    await tester.pumpAndSettle();
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    await tester.pumpAndSettle();

    expect(composerClosedReason, StreamSnackbarClosedReason.remove);
  });

  testWidgets("StreamScaffold removes a scope snackbar once a popup's newer one shows", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    StreamSnackbarClosedReason? pageClosedReason;
    final page = pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    unawaited(page.closed.then((reason) => pageClosedReason = reason));
    await tester.pumpAndSettle();
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    await tester.pumpAndSettle();

    expect(pageClosedReason, StreamSnackbarClosedReason.remove);
  });

  testWidgets("StreamScaffold does not show a replaced scope snackbar again once the popup's closes", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    await tester.pumpAndSettle();
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    await tester.pumpAndSettle();

    popupMessenger.removeCurrent();
    await tester.pumpAndSettle();

    expect(_paintedCopies(tester, 'Page'), 0);
  });

  testWidgets('a scope snackbar replaced during its entrance never reports it was visible', (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final visible = <String>[];
    final page = StreamSnackbar(
      message: const Text('Page'),
      onVisible: () => visible.add('Page'),
    );
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(page);
    await tester.pump();
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    await tester.pumpAndSettle();

    expect(visible, isEmpty);
  });

  testWidgets("StreamScaffold drops the scope's waiting snackbars when a popup's snackbar starts", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    pageMessenger.show(StreamSnackbar(message: const Text('Page next')), replace: false);
    await tester.pumpAndSettle();
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    await tester.pumpAndSettle();

    expect(_paintedCopies(tester, 'Composer'), 1);
    expect(find.text('Page next'), findsNothing);
  });

  testWidgets("StreamScaffold shows a scope snackbar at once over a popup's leaving one", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    popupMessenger.show(StreamSnackbar(message: const Text('Composer next')), replace: false);
    await tester.pumpAndSettle();
    popupMessenger.hideCurrent();
    await tester.pump(const Duration(milliseconds: 50));
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    // Before the composer's exit would have finished.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(_paintedCopies(tester, 'Page'), 1);
    expect(_paintedCopies(tester, 'Composer'), 0);
  });

  testWidgets("StreamScaffold drops a popup's waiting snackbars when a scope snackbar starts", (tester) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    popupMessenger.show(StreamSnackbar(message: const Text('Composer next')), replace: false);
    await tester.pumpAndSettle();
    popupMessenger.hideCurrent();
    await tester.pump(const Duration(milliseconds: 50));
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    await tester.pumpAndSettle();

    expect(find.text('Composer next'), findsNothing);
  });

  testWidgets("StreamScaffold keeps the reason of a popup's leaving snackbar when a scope snackbar starts", (
    tester,
  ) async {
    final bodyKey = GlobalKey();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    final popupMessenger = StreamSnackbarMessenger.of(popupKey.currentContext!);
    StreamSnackbarClosedReason? composerClosedReason;
    final composer = popupMessenger.show(StreamSnackbar(message: const Text('Composer')));
    unawaited(composer.closed.then((reason) => composerClosedReason = reason));
    await tester.pumpAndSettle();
    popupMessenger.hideCurrent();
    await tester.pump(const Duration(milliseconds: 50));
    final pageMessenger = StreamSnackbarMessenger.of(bodyKey.currentContext!);
    pageMessenger.show(StreamSnackbar(message: const Text('Page')));
    await tester.pumpAndSettle();

    expect(composerClosedReason, StreamSnackbarClosedReason.dismiss);
  });

  testWidgets("a popup's snackbar does not show on a page pushed over its StreamScaffold", (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottom: StreamSnackbarPopup(
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    await _showSnackbar(tester, popupKey);
    await _push(tester, navigatorKey, const StreamScaffold(body: SizedBox.expand()));

    expect(_paintedCopies(tester), 0);
  });

  testWidgets('StreamScaffold leaves the snackbars of a popup with its own messenger to the popup', (tester) async {
    final popupMessenger = StreamSnackbarMessenger();
    addTearDown(popupMessenger.dispose);
    final popupKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottomAccessory: const SizedBox(height: _kBarHeight),
        bottom: StreamSnackbarPopup.withState(
          messenger: popupMessenger,
          child: SizedBox(key: popupKey, height: _kBarHeight),
        ),
      ),
    );
    popupMessenger.show(StreamSnackbar(message: const Text(_kMessage)));
    await tester.pumpAndSettle();

    expect(_snackbarRect(tester).bottom, _rectOf(tester, popupKey).top - _kMargin);
  });

  testWidgets('a snackbar shown just after its page pops shows on the page below', (tester) async {
    final firstBottomKey = GlobalKey();
    final secondBodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottom: SizedBox(key: firstBottomKey, height: _kBarHeight),
      ),
    );
    await _push(tester, navigatorKey, StreamScaffold(body: SizedBox.expand(key: secondBodyKey)));

    final messenger = StreamSnackbarMessenger.of(secondBodyKey.currentContext!);
    navigatorKey.currentState!.pop();
    messenger.show(StreamSnackbar(message: const Text(_kMessage)));
    await tester.pumpAndSettle();

    expect(_paintedCopies(tester), 1);
    expect(_snackbarRect(tester).bottom, _rectOf(tester, firstBottomKey).top - _kMargin);
  });

  testWidgets('a snackbar from a page without a StreamScaffold stays hidden under that opaque page', (
    tester,
  ) async {
    final plainBodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: const StreamScaffold(body: SizedBox.expand()),
    );
    await _push(tester, navigatorKey, Scaffold(body: SizedBox.expand(key: plainBodyKey)));
    await _showSnackbar(tester, plainBodyKey);

    expect(_paintedCopies(tester), 0);
  });

  testWidgets('a snackbar under a dialog without a StreamScaffold shows on the StreamScaffold beneath', (
    tester,
  ) async {
    final bottomKey = GlobalKey();
    final dialogKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottom: SizedBox(key: bottomKey, height: _kBarHeight),
      ),
    );
    await _showDialog(tester, navigatorKey, SizedBox(key: dialogKey, width: 100, height: 100));
    await _showSnackbar(tester, dialogKey);

    expect(_paintedCopies(tester), 1);
    expect(_snackbarRect(tester).bottom, _rectOf(tester, bottomKey).top - _kMargin);
  });

  testWidgets('a StreamScaffold inside a dialog shows the scope snackbar alongside the page beneath', (
    tester,
  ) async {
    final dialogBodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: const StreamScaffold(body: SizedBox.expand()),
    );
    await _showDialog(
      tester,
      navigatorKey,
      SizedBox(
        width: 300,
        height: 300,
        child: StreamScaffold(body: SizedBox.expand(key: dialogBodyKey)),
      ),
    );
    await _showSnackbar(tester, dialogBodyKey);

    expect(_paintedCopies(tester), 2);
  });

  testWidgets('StreamSnackbarScope shows the snackbar once when a StreamScaffold mounts with one queued', (
    tester,
  ) async {
    final messenger = StreamSnackbarMessenger();
    addTearDown(messenger.dispose);
    messenger.show(StreamSnackbar(message: const Text(_kMessage)));
    // Skips the entry fade, so the first frame paints the snackbar outright.
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      accessibleNavigation: true,
    );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await _pumpApp(
      tester,
      messenger: messenger,
      home: const StreamScaffold(body: SizedBox.expand()),
    );

    expect(_paintedCopies(tester), 1);
  });

  testWidgets('StreamSnackbarScope paints a showing snackbar in the frame the last StreamScaffold leaves', (
    tester,
  ) async {
    final plainBodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: Scaffold(body: SizedBox.expand(key: plainBodyKey)),
    );
    await _push(tester, navigatorKey, const StreamScaffold(body: SizedBox.expand()));
    await _showSnackbar(tester, plainBodyKey);

    // Once the leaving page's copy is gone, only the scope's copy is left; it
    // must be painted in every such frame, starting with the first.
    navigatorKey.currentState!.pop();
    final paintedAfterTheScaffoldLeft = <int>[];
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final onlyTheScopeCopyIsLeft = find.text(_kMessage).evaluate().length == 1;
      if (onlyTheScopeCopyIsLeft) paintedAfterTheScaffoldLeft.add(_paintedCopies(tester));
    }

    expect(paintedAfterTheScaffoldLeft, allOf(isNotEmpty, everyElement(1)));
  });

  testWidgets('StreamSnackbarScope shows snackbars itself again after the last StreamScaffold pops', (tester) async {
    final plainBodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: Scaffold(body: SizedBox.expand(key: plainBodyKey)),
    );
    await _push(tester, navigatorKey, const StreamScaffold(body: SizedBox.expand()));
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();

    await _showSnackbar(tester, plainBodyKey);

    expect(_paintedCopies(tester), 1);
  });

  testWidgets('a scope snackbar shown in a StreamScaffold reaches semantics once', (tester) async {
    final semantics = tester.ensureSemantics();
    final bodyKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(body: SizedBox.expand(key: bodyKey)),
    );
    await _showSnackbar(tester, bodyKey);

    expect(find.bySemanticsLabel(_kMessage), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a scope snackbar reaches semantics once after the last StreamScaffold pops', (tester) async {
    final semantics = tester.ensureSemantics();
    final plainBodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: Scaffold(body: SizedBox.expand(key: plainBodyKey)),
    );
    await _push(tester, navigatorKey, const StreamScaffold(body: SizedBox.expand()));
    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await _showSnackbar(tester, plainBodyKey);

    expect(find.bySemanticsLabel(_kMessage), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('StreamSnackbarScope stops tickers in its own copy while a StreamScaffold shows the snackbar', (
    tester,
  ) async {
    final bodyKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(body: SizedBox.expand(key: bodyKey)),
    );
    await _showSnackbar(tester, bodyKey);

    expect(TickerMode.valuesOf(_hiddenCopy(tester)).enabled, isFalse);
  });

  testWidgets('StreamSnackbarScope keeps focus out of its own copy while a StreamScaffold shows the snackbar', (
    tester,
  ) async {
    final messenger = StreamSnackbarMessenger();
    addTearDown(messenger.dispose);

    await _pumpApp(
      tester,
      messenger: messenger,
      home: const StreamScaffold(body: SizedBox.expand()),
    );
    messenger.show(
      StreamSnackbar(
        message: const Text(_kMessage),
        action: StreamSnackbarAction(label: const Text('Undo'), onPressed: () {}),
      ),
    );
    await tester.pumpAndSettle();
    final hiddenAction = find.descendant(
      of: find.byElementPredicate((element) => element == _hiddenCopy(tester)),
      matching: find.text('Undo'),
    );
    final focusNode = Focus.of(tester.element(hiddenAction));

    focusNode.requestFocus();
    await tester.pump();

    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('the action of a scope snackbar in a StreamScaffold dismisses that snackbar', (tester) async {
    final scopeMessenger = StreamSnackbarMessenger();
    final popupMessenger = StreamSnackbarMessenger();
    addTearDown(scopeMessenger.dispose);
    addTearDown(popupMessenger.dispose);

    await _pumpApp(
      tester,
      messenger: scopeMessenger,
      home: StreamSnackbarPopup.withState(
        messenger: popupMessenger,
        child: const StreamScaffold(body: SizedBox.expand()),
      ),
    );
    var pressed = 0;
    StreamSnackbarClosedReason? closedReason;
    final controller = scopeMessenger.show(
      StreamSnackbar(
        message: const Text(_kMessage),
        action: StreamSnackbarAction(label: const Text('Undo'), onPressed: () => pressed++),
      ),
    );
    unawaited(controller.closed.then((reason) => closedReason = reason));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Undo').hitTestable());
    await tester.pumpAndSettle();

    expect((closedReason, pressed, scopeMessenger.currentSnackbar), (StreamSnackbarClosedReason.action, 1, null));
  });

  testWidgets('a scope snackbar times out once when a StreamScaffold is pushed during its entrance', (tester) async {
    final bodyKey = GlobalKey();
    final navigatorKey = GlobalKey<NavigatorState>();
    var visibleCount = 0;
    StreamSnackbarClosedReason? closedReason;

    await _pumpApp(
      tester,
      navigatorKey: navigatorKey,
      home: StreamScaffold(body: SizedBox.expand(key: bodyKey)),
    );
    final controller = StreamSnackbarMessenger.of(bodyKey.currentContext!).show(
      StreamSnackbar(message: const Text(_kMessage), onVisible: () => visibleCount++),
    );
    unawaited(controller.closed.then((reason) => closedReason = reason));
    await tester.pump(const Duration(milliseconds: 100));
    navigatorKey.currentState!
        .push(MaterialPageRoute<void>(builder: (_) => const StreamScaffold(body: SizedBox.expand())))
        .ignore();

    // 250 ms to enter, 5 s on screen and 250 ms to leave.
    await _pumpFrames(tester, const Duration(milliseconds: 5300));
    expect(closedReason, isNull);
    await _pumpFrames(tester, const Duration(milliseconds: 400));

    expect((closedReason, visibleCount), (StreamSnackbarClosedReason.timeout, 1));
  });

  testWidgets('swiping a scope snackbar in a StreamScaffold away shows the next one', (tester) async {
    final messenger = StreamSnackbarMessenger();
    addTearDown(messenger.dispose);

    await _pumpApp(
      tester,
      messenger: messenger,
      home: const StreamScaffold(body: SizedBox.expand()),
    );
    StreamSnackbarClosedReason? closedReason;
    final first = messenger.show(StreamSnackbar(message: const Text(_kMessage)));
    unawaited(first.closed.then((reason) => closedReason = reason));
    messenger.show(StreamSnackbar(message: const Text('Next')), replace: false);
    await tester.pumpAndSettle();

    await tester.drag(find.text(_kMessage).hitTestable(), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(closedReason, StreamSnackbarClosedReason.swipe);
    expect(_paintedCopies(tester, 'Next'), 1);
  });

  testWidgets('nested scopes each show their snackbar in their own StreamScaffold', (tester) async {
    final outerMessenger = StreamSnackbarMessenger();
    addTearDown(outerMessenger.dispose);
    final outerBottomKey = GlobalKey();
    final innerBottomKey = GlobalKey();
    final innerBodyKey = GlobalKey();

    await _pumpApp(
      tester,
      messenger: outerMessenger,
      home: StreamScaffold(
        body: StreamSnackbarScope(
          child: StreamScaffold(
            body: SizedBox.expand(key: innerBodyKey),
            bottom: SizedBox(key: innerBottomKey, height: _kBarHeight),
          ),
        ),
        bottom: SizedBox(key: outerBottomKey, height: _kBarHeight),
      ),
    );
    outerMessenger.show(StreamSnackbar(message: const Text('Outer')));
    StreamSnackbarMessenger.of(innerBodyKey.currentContext!).show(StreamSnackbar(message: const Text('Inner')));
    await tester.pumpAndSettle();

    expect((_paintedCopies(tester, 'Outer'), _paintedCopies(tester, 'Inner')), (1, 1));
    expect(_snackbarRect(tester, 'Outer').bottom, _rectOf(tester, outerBottomKey).top - _kMargin);
    expect(_snackbarRect(tester, 'Inner').bottom, _rectOf(tester, innerBottomKey).top - _kMargin);
  });

  testWidgets('a StreamScaffold body keeps its state and focus while a scope snackbar comes and goes', (
    tester,
  ) async {
    final messenger = StreamSnackbarMessenger();
    addTearDown(messenger.dispose);
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await _pumpApp(
      tester,
      messenger: messenger,
      home: StreamScaffold(body: TextField(focusNode: focusNode)),
    );
    focusNode.requestFocus();
    await tester.pump();
    final fieldState = tester.state(find.byType(EditableText));

    messenger.show(StreamSnackbar(message: const Text(_kMessage)));
    await tester.pumpAndSettle();
    messenger.hideCurrent();
    await tester.pumpAndSettle();

    expect(tester.state(find.byType(EditableText)), same(fieldState));
    expect(focusNode.hasFocus, isTrue);
  });
}

const _kMessage = 'Message copied';
const double _kBarHeight = 56;
const double _kMargin = 12;

Future<void> _pumpApp(
  WidgetTester tester, {
  required Widget home,
  GlobalKey<NavigatorState>? navigatorKey,
  StreamSnackbarMessenger? messenger,
}) {
  final streamTheme = StreamTheme(
    snackbarTheme: const StreamSnackbarThemeData(
      style: StreamSnackbarStyle(margin: EdgeInsets.all(_kMargin)),
    ),
  );

  return tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      theme: ThemeData(extensions: [streamTheme]),
      builder: (context, child) => switch (messenger) {
        final messenger? => StreamSnackbarScope.withState(messenger: messenger, child: child!),
        null => StreamSnackbarScope(child: child!),
      },
      home: home,
    ),
  );
}

Future<void> _push(WidgetTester tester, GlobalKey<NavigatorState> navigatorKey, Widget page) async {
  navigatorKey.currentState!.push(MaterialPageRoute<void>(builder: (_) => page)).ignore();
  await tester.pumpAndSettle();
}

Future<void> _showDialog(WidgetTester tester, GlobalKey<NavigatorState> navigatorKey, Widget content) async {
  showDialog<void>(
    context: navigatorKey.currentContext!,
    builder: (_) => Center(child: content),
  ).ignore();
  await tester.pumpAndSettle();
}

Future<void> _showSnackbar(WidgetTester tester, GlobalKey key) async {
  StreamSnackbarMessenger.of(key.currentContext!).show(StreamSnackbar(message: const Text(_kMessage)));
  await tester.pumpAndSettle();
}

Future<void> _pumpFrames(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 16);
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += frame) {
    await tester.pump(frame);
  }
}

Rect _snackbarRect(WidgetTester tester, [String text = _kMessage]) {
  final snackbars = find.ancestor(of: find.text(text), matching: find.byType(StreamSnackbar));
  final painted = snackbars.evaluate().where((element) => _isPainted(element.renderObject!));
  return tester.getRect(find.byElementPredicate(painted.contains));
}

Rect _rectOf(WidgetTester tester, GlobalKey key) => tester.getRect(find.byKey(key));

// The scope's own copy of the snackbar, which it keeps unpainted while a
// StreamScaffold shows the snackbar.
Element _hiddenCopy(WidgetTester tester) {
  return find.byType(StreamSnackbar).evaluate().singleWhere((element) => !_isPainted(element.renderObject!));
}

// The number of copies of [text] the last frame painted: onstage, not inside a
// subtree a render object skips painting, and not waiting on a repaint the
// frame missed. A fade at zero opacity still counts as painted, so entry
// animations and page transitions don't hide a copy.
int _paintedCopies(WidgetTester tester, [String text = _kMessage]) {
  return find.text(text).evaluate().where((element) => _isPainted(element.renderObject!)).length;
}

bool _isPainted(RenderObject renderObject) {
  var child = renderObject;
  var parent = child.parent;
  while (parent != null) {
    if (parent.debugNeedsPaint) return false;
    final isFade = parent is RenderOpacity || parent is RenderAnimatedOpacity;
    if (!isFade && !parent.paintsChild(child)) return false;
    child = parent;
    parent = child.parent;
  }
  return true;
}
