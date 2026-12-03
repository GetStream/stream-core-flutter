import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_core_flutter/core.dart';

void main() {
  testWidgets('StreamScaffold rests the bottom accessory on a docked bottom', (tester) async {
    final bottomKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: const _Body(),
        bottomAccessory: const _Accessory(),
        bottom: SizedBox(key: bottomKey, height: _kBarHeight),
      ),
    );

    expect(_accessoryRect(tester).bottom, _rectOf(tester, bottomKey).top);
  });

  testWidgets('StreamScaffold insets the body by the bottom accessory and a gap above a docked bottom', (tester) async {
    await _pumpApp(
      tester,
      home: const StreamScaffold(
        body: _Body(),
        bottomAccessory: _Accessory(),
        bottom: SizedBox(height: _kBarHeight),
      ),
    );

    expect(_bodyPadding(tester).bottom, _kAccessoryHeight + _gap(tester));
  });

  testWidgets('StreamScaffold rests the bottom accessory on a floating bottom', (tester) async {
    final bottomKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        bottomSurfaceStyle: StreamSurfaceStyle.floating,
        body: const _Body(),
        bottomAccessory: const _Accessory(),
        bottom: SizedBox(key: bottomKey, height: _kBarHeight),
      ),
    );

    expect(_accessoryRect(tester).bottom, _rectOf(tester, bottomKey).top);
  });

  testWidgets('StreamScaffold insets the body by a floating bottom, the bottom accessory and a gap', (tester) async {
    await _pumpApp(
      tester,
      home: const StreamScaffold(
        bottomSurfaceStyle: StreamSurfaceStyle.floating,
        body: _Body(),
        bottomAccessory: _Accessory(),
        bottom: SizedBox(height: _kBarHeight),
      ),
    );

    expect(_bodyPadding(tester).bottom, _kBarHeight + _kAccessoryHeight + _gap(tester));
  });

  testWidgets('StreamScaffold without a bottom rests the bottom accessory on the bottom inset', (tester) async {
    _setViewPadding(tester, bottom: _kHomeIndicator);

    await _pumpApp(
      tester,
      home: const StreamScaffold(body: _Body(), bottomAccessory: _Accessory()),
    );

    expect(_accessoryRect(tester).bottom, _screenHeight(tester) - _kHomeIndicator);
  });

  testWidgets('StreamScaffold without a bottom insets the body by the bottom inset, the accessory and a gap', (
    tester,
  ) async {
    _setViewPadding(tester, bottom: _kHomeIndicator);

    await _pumpApp(
      tester,
      home: const StreamScaffold(body: _Body(), bottomAccessory: _Accessory()),
    );

    expect(_bodyPadding(tester).bottom, _kHomeIndicator + _kAccessoryHeight + _gap(tester));
  });

  testWidgets('StreamScaffold rests the bottom accessory on the bottom inset above a shorter floating bottom', (
    tester,
  ) async {
    _setViewPadding(tester, bottom: _kHomeIndicator);

    await _pumpApp(
      tester,
      home: const StreamScaffold(
        bottomSurfaceStyle: StreamSurfaceStyle.floating,
        body: _Body(),
        bottomAccessory: _Accessory(),
        bottom: SizedBox(height: _kHomeIndicator / 2),
      ),
    );

    expect(_accessoryRect(tester).bottom, _screenHeight(tester) - _kHomeIndicator);
  });

  testWidgets('StreamScaffold rests the bottom accessory on a docked bottom that owns the bottom inset', (
    tester,
  ) async {
    _setViewPadding(tester, bottom: _kHomeIndicator);
    final bottomKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: const _Body(),
        bottomAccessory: const _Accessory(),
        bottom: SizedBox(key: bottomKey, height: _kBarHeight),
      ),
    );

    expect(_accessoryRect(tester).bottom, _rectOf(tester, bottomKey).top);
  });

  testWidgets('StreamScaffold leaves the bottom inset out of the body inset above a docked bottom', (tester) async {
    _setViewPadding(tester, bottom: _kHomeIndicator);

    await _pumpApp(
      tester,
      home: const StreamScaffold(
        body: _Body(),
        bottomAccessory: _Accessory(),
        bottom: SizedBox(height: _kBarHeight),
      ),
    );

    expect(_bodyPadding(tester).bottom, _kAccessoryHeight + _gap(tester));
  });

  testWidgets('StreamScaffold insets the body again when the bottom switches from docked to floating', (tester) async {
    Widget scaffold(StreamSurfaceStyle bottomSurfaceStyle) {
      return StreamScaffold(
        bottomSurfaceStyle: bottomSurfaceStyle,
        body: const _Body(),
        bottomAccessory: const _Accessory(),
        bottom: const SizedBox(height: _kBarHeight),
      );
    }

    await _pumpApp(tester, home: scaffold(StreamSurfaceStyle.regular));
    await _pumpApp(tester, home: scaffold(StreamSurfaceStyle.floating));

    expect(_bodyPadding(tester).bottom, _kBarHeight + _kAccessoryHeight + _gap(tester));
  });

  testWidgets('StreamScaffold moves the bottom accessory when the bottom inset changes', (tester) async {
    _setViewPadding(tester, bottom: _kHomeIndicator);
    await _pumpApp(
      tester,
      home: const StreamScaffold(body: _Body(), bottomAccessory: _Accessory()),
    );

    _setViewPadding(tester, bottom: 0);
    await tester.pump();

    expect(_accessoryRect(tester).bottom, _screenHeight(tester));
  });

  testWidgets('StreamScaffold without a bottom rests the bottom accessory above the keyboard', (tester) async {
    _setKeyboard(tester, height: _kKeyboard);

    await _pumpApp(
      tester,
      home: const StreamScaffold(body: _Body(), bottomAccessory: _Accessory()),
    );

    expect(_accessoryRect(tester).bottom, _screenHeight(tester) - _kKeyboard);
  });

  testWidgets('StreamScaffold rests the bottom accessory on a floating bottom above the keyboard', (tester) async {
    _setKeyboard(tester, height: _kKeyboard);
    final bottomKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        bottomSurfaceStyle: StreamSurfaceStyle.floating,
        body: const _Body(),
        bottomAccessory: const _Accessory(),
        bottom: SizedBox(key: bottomKey, height: _kBarHeight),
      ),
    );

    expect(_accessoryRect(tester).bottom, _rectOf(tester, bottomKey).top);
  });

  testWidgets('StreamScaffold leaves the bottom accessory on its bottom behind the keyboard when it does not resize', (
    tester,
  ) async {
    _setKeyboard(tester, height: _kKeyboard);

    await _pumpApp(
      tester,
      home: const StreamScaffold(
        resizeToAvoidBottomInset: false,
        body: _Body(),
        bottomAccessory: _Accessory(),
        bottom: SizedBox(height: _kBarHeight),
      ),
    );

    expect(_accessoryRect(tester).bottom, _screenHeight(tester) - _kBarHeight);
  });

  testWidgets('StreamScaffold floats the bottom accessory over the body', (tester) async {
    final bodyKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: SizedBox.expand(key: bodyKey),
        bottomAccessory: const _Accessory(),
        bottom: const SizedBox(height: _kBarHeight),
      ),
    );

    expect(_rectOf(tester, bodyKey).bottom, _screenHeight(tester) - _kBarHeight);
  });

  testWidgets('StreamScaffold rests the bottom accessory on a docked bottom above the keyboard', (tester) async {
    _setKeyboard(tester, height: _kKeyboard);

    await _pumpApp(
      tester,
      home: const StreamScaffold(
        body: SizedBox.expand(),
        bottomAccessory: _Accessory(),
        bottom: SizedBox(height: _kBarHeight),
      ),
    );

    expect(_accessoryRect(tester).bottom, _screenHeight(tester) - _kKeyboard - _kBarHeight);
  });

  testWidgets('StreamScaffold fits a bottom accessory taller than the space above a docked bottom', (tester) async {
    final accessoryKey = GlobalKey();

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: const _Body(),
        bottomAccessory: SizedBox(key: accessoryKey, height: 10000),
        bottom: const SizedBox(height: _kBarHeight),
      ),
    );

    final accessoryRect = _rectOf(tester, accessoryKey);
    expect(accessoryRect.top, 0);
    expect(accessoryRect.bottom, _screenHeight(tester) - _kBarHeight);
  });

  testWidgets('StreamScaffold adds no inset for a bottom accessory with no height', (tester) async {
    await _pumpApp(
      tester,
      home: const StreamScaffold(
        bottomSurfaceStyle: StreamSurfaceStyle.floating,
        body: _Body(),
        bottomAccessory: SizedBox.shrink(),
        bottom: SizedBox(height: _kBarHeight),
      ),
    );

    expect(_bodyPadding(tester).bottom, _kBarHeight);
  });

  testWidgets('StreamScaffold gives the bottom accessory no vertical padding', (tester) async {
    _setViewPadding(tester, top: _kStatusBar, bottom: _kHomeIndicator);
    late EdgeInsets padding;

    await _pumpApp(
      tester,
      home: StreamScaffold(
        body: const SizedBox.expand(),
        bottomAccessory: Builder(
          builder: (context) {
            padding = MediaQuery.paddingOf(context);
            return const _Accessory();
          },
        ),
      ),
    );

    expect(padding.top, 0);
    expect(padding.bottom, 0);
  });

  testWidgets('StreamScaffold keeps the body state when the bottom accessory comes and goes', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    Widget scaffold({required bool showAccessory}) {
      return StreamScaffold(
        body: ListView.builder(
          controller: controller,
          itemBuilder: (context, index) => SizedBox(height: 50, child: Text('$index')),
        ),
        bottomAccessory: showAccessory ? const _Accessory() : null,
        bottom: const SizedBox(height: _kBarHeight),
      );
    }

    await _pumpApp(tester, home: scaffold(showAccessory: false));
    controller.jumpTo(500);
    await tester.pump();

    await _pumpApp(tester, home: scaffold(showAccessory: true));
    expect(controller.offset, 500);

    await _pumpApp(tester, home: scaffold(showAccessory: false));
    expect(controller.offset, 500);
  });
}

const double _kBarHeight = 56;
const double _kAccessoryHeight = 44;
const double _kHomeIndicator = 34;
const double _kStatusBar = 24;
const double _kKeyboard = 300;

// A full-width accessory of a fixed height.
class _Accessory extends StatelessWidget {
  const _Accessory();

  @override
  Widget build(BuildContext context) => const SizedBox(height: _kAccessoryHeight);
}

// A body that fills the scaffold.
class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

Future<void> _pumpApp(WidgetTester tester, {required Widget home}) {
  return tester.pumpWidget(MaterialApp(home: home));
}

void _setViewPadding(WidgetTester tester, {double top = 0, double bottom = 0}) {
  final ratio = tester.view.devicePixelRatio;
  tester.view.padding = FakeViewPadding(top: top * ratio, bottom: bottom * ratio);
  tester.view.viewPadding = FakeViewPadding(top: top * ratio, bottom: bottom * ratio);
  addTearDown(tester.view.reset);
}

void _setKeyboard(WidgetTester tester, {required double height}) {
  tester.view.viewInsets = FakeViewPadding(bottom: height * tester.view.devicePixelRatio);
  addTearDown(tester.view.reset);
}

double _screenHeight(WidgetTester tester) => tester.view.physicalSize.height / tester.view.devicePixelRatio;

Rect _accessoryRect(WidgetTester tester) => tester.getRect(find.byType(_Accessory));

// The gap the scaffold keeps between the body and the accessory.
double _gap(WidgetTester tester) => tester.element(find.byType(_Body)).streamSpacing.md;

EdgeInsets _bodyPadding(WidgetTester tester) => MediaQuery.paddingOf(tester.element(find.byType(_Body)));

Rect _rectOf(WidgetTester tester, GlobalKey key) => tester.getRect(find.byKey(key));
