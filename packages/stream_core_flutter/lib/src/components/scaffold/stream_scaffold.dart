import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/material.dart';

import '../../theme/components/stream_app_bar_theme.dart';
import '../../theme/semantics/stream_color_scheme.dart';
import '../../theme/stream_surface_style.dart';
import '../../theme/stream_theme_extensions.dart';
import '../snackbar/stream_snackbar.dart';
import '../toolbar/stream_app_bar.dart';

/// A scaffold for full-page surfaces in the Stream design system.
///
/// [StreamScaffold] composes four slots — [appBar], [body], [bottom] and
/// [bottomAccessory] — and enlarges the body's [MediaQuery] padding by the
/// extent of any floating bar or accessory so that standard scrollables
/// ([ListView]/[GridView]) and [SafeArea] inset their content automatically,
/// without knowing about the layout.
///
/// ## Floating vs. regular
///
/// The [appBar] slot resolves its surface style via a three-step chain:
///
/// 1. Per-instance [appBarSurfaceStyle] on this widget.
/// 2. [StreamAppBarStyle.surfaceStyle] from the ambient [StreamAppBarTheme].
/// 3. The ambient [StreamSurfaceStyle] ([StreamSurfaceStyle.floating] or
///    [StreamSurfaceStyle.regular]).
///
/// The [bottom] slot holds an arbitrary widget — a composer, a nav bar, a bottom
/// app bar — so it reads no single component's theme. It resolves via:
///
/// 1. Per-instance [bottomSurfaceStyle] on this widget.
/// 2. The ambient [StreamSurfaceStyle].
///
/// * [StreamSurfaceStyle.floating] on the app bar — the body extends *behind*
///   the app bar; the body's `MediaQuery.padding.top` is set to the app-bar
///   height so content rests clear of the bar.
/// * [StreamSurfaceStyle.floating] on the bottom widget — the body extends *behind* the bottom
///   widget; the body's `MediaQuery.padding.bottom` is set to the measured height
///   of that widget.
/// * `regular` for either slot — no overlap; the slot occupies its own space
///   and the corresponding inset is `0.0`.
///
/// This resolution does not read a `style` set directly on the slot widget. A bar
/// or composer that pins its own `surfaceStyle` can float while this scaffold
/// keeps the slot docked and publishes no inset. To keep the layout and chrome in
/// sync, set the matching [appBarSurfaceStyle] / [bottomSurfaceStyle] here, or
/// drive both from the ambient [StreamSurfaceStyle].
///
/// ## Snackbars
///
/// Snackbars shown through the nearest enclosing [StreamSnackbarScope] rest
/// above [bottom] and [bottomAccessory], and above the on-screen keyboard while
/// [resizeToAvoidBottomInset] is true. A scaffold nested in another scaffold
/// under the same scope leaves them to the outer one, while scaffolds side by
/// side each show them.
///
/// ## Drawer support
///
/// Provide a [drawer] and/or [endDrawer] to add slide-in side panels; a widget
/// in [appBar] can open one via `Scaffold.of(context).openDrawer()` — for
/// example a chat SDK's channel-list header menu button.
///
/// ## Reading the insets
///
/// Standard scrollables auto-inset. Widgets that do not consume
/// `MediaQuery.padding` (e.g. a [CustomScrollView] or a `ScrollablePositionedList`)
/// can read it explicitly and apply it as scroll padding:
///
/// ```dart
/// final padding = MediaQuery.paddingOf(context);
/// // apply padding.top / padding.bottom as the scroll view's padding …
/// ```
///
/// {@tool snippet}
///
/// ```dart
/// StreamScaffold(
///   appBar: StreamAppBar(title: Text('Home')),
///   body: ListView(/* … */),
///   bottom: StreamBottomNavBar(/* … */),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [StreamAppBar], the standard floating/regular app bar.
///  * [StreamBottomAppBar], the standard toolbar for the bottom slot.
class StreamScaffold extends StatelessWidget {
  /// Creates a Stream scaffold.
  const StreamScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottom,
    this.bottomAccessory,
    this.drawer,
    this.onDrawerChanged,
    this.endDrawer,
    this.onEndDrawerChanged,
    this.drawerScrimColor,
    this.drawerEdgeDragWidth,
    this.drawerEnableOpenDragGesture = true,
    this.endDrawerEnableOpenDragGesture = true,
    this.drawerDragStartBehavior = .start,
    this.drawerBarrierDismissible = true,
    this.appBarSurfaceStyle,
    this.bottomSurfaceStyle,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.restorationId,
  });

  /// An optional app bar displayed at the top of the scaffold.
  ///
  /// Must implement [PreferredSizeWidget]. Its measured height becomes the
  /// body's top inset when floating.
  final PreferredSizeWidget? appBar;

  /// The primary content of the scaffold.
  ///
  /// The body's [MediaQuery] padding is enlarged by the extent of any floating
  /// bar so standard scrollables inset their content automatically.
  final Widget body;

  /// An optional widget displayed at the bottom of the scaffold.
  ///
  /// When [bottomSurfaceStyle] is [StreamSurfaceStyle.floating] this widget
  /// overlaps the body; otherwise it sits below it.
  ///
  /// A docked (regular) bottom rides above the on-screen keyboard rather than
  /// being covered by it — intended for a composer, though a nav bar placed
  /// here lifts with the keyboard too.
  final Widget? bottom;

  /// An optional widget that floats over the [body], right above [bottom].
  ///
  /// It floats whatever the [bottomSurfaceStyle]. The body's bottom padding
  /// grows by its height plus a gap, so scrollables rest clear of it, and
  /// snackbars rest on it. It spans the full width with no vertical
  /// [MediaQuery] padding, so consider wrapping it in a [Padding] for side
  /// margins.
  final Widget? bottomAccessory;

  /// A panel displayed to the side of the [body], often hidden on mobile
  /// devices. Swipes in from either [TextDirection.ltr] start side or
  /// [TextDirection.rtl] start side.
  final Widget? drawer;

  /// Called when the [drawer] changes to open or closed.
  final DrawerCallback? onDrawerChanged;

  /// A panel displayed to the opposite side of the [body] from the [drawer].
  final Widget? endDrawer;

  /// Called when the [endDrawer] changes to open or closed.
  final DrawerCallback? onEndDrawerChanged;

  /// The color of the scrim that darkens the [body] while a drawer is open.
  ///
  /// When null the ambient [DrawerThemeData.scrimColor] is used.
  final Color? drawerScrimColor;

  /// The width of the edge area within which a horizontal swipe opens the
  /// [drawer].
  ///
  /// When null a platform-dependent default is used.
  final double? drawerEdgeDragWidth;

  /// Whether the [drawer] can be opened with an edge-swipe gesture.
  ///
  /// Defaults to `true`.
  final bool drawerEnableOpenDragGesture;

  /// Whether the [endDrawer] can be opened with an edge-swipe gesture.
  ///
  /// Defaults to `true`.
  final bool endDrawerEnableOpenDragGesture;

  /// The way a drawer's open-drag gesture is handled.
  ///
  /// Defaults to [DragStartBehavior.start].
  final DragStartBehavior drawerDragStartBehavior;

  /// Whether tapping the scrim dismisses an open drawer.
  ///
  /// Defaults to `true`.
  final bool drawerBarrierDismissible;

  /// Per-instance override for the app bar's surface style.
  ///
  /// When null the value is resolved from [StreamAppBarStyle.surfaceStyle]
  /// in the ambient [StreamAppBarTheme], falling back to the ambient
  /// [StreamSurfaceStyle].
  final StreamSurfaceStyle? appBarSurfaceStyle;

  /// Per-instance override for the [bottom] slot's surface style.
  ///
  /// When null the value falls back to the ambient [StreamSurfaceStyle]. The
  /// bottom slot holds an arbitrary widget (a composer, a nav bar, a bottom app
  /// bar), so — unlike [appBarSurfaceStyle] — it is not resolved from any single
  /// component theme.
  final StreamSurfaceStyle? bottomSurfaceStyle;

  /// The background color of the scaffold.
  ///
  /// Defaults to [StreamColorScheme.backgroundApp].
  final Color? backgroundColor;

  /// Whether the scaffold should resize to avoid the on-screen keyboard.
  ///
  /// Defaults to `true`.
  final bool resizeToAvoidBottomInset;

  /// Restoration ID to save and restore the state of the scaffold.
  ///
  /// When null the scaffold's internal state (such as an open drawer) is not
  /// restored.
  final String? restorationId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.streamColorScheme;

    final surfaceStyle = context.streamSurfaceStyle;

    final effectiveAppBarSurfaceStyle = appBarSurfaceStyle ?? StreamAppBar.resolveSurfaceStyle(context);

    final effectiveBottomSurfaceStyle = bottomSurfaceStyle ?? surfaceStyle;

    final effectiveBackgroundColor = backgroundColor ?? colorScheme.backgroundApp;

    final appBarFloating = effectiveAppBarSurfaceStyle == .floating;
    final bottomFloating = effectiveBottomSurfaceStyle == .floating && bottom != null;

    return Scaffold(
      backgroundColor: effectiveBackgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      restorationId: restorationId,
      // The appBar always occupies the Scaffold's standard slot;
      // extendBodyBehindAppBar controls whether the body overlaps it.
      appBar: appBar,
      drawer: drawer,
      onDrawerChanged: onDrawerChanged,
      endDrawer: endDrawer,
      onEndDrawerChanged: onEndDrawerChanged,
      drawerScrimColor: drawerScrimColor,
      drawerEdgeDragWidth: drawerEdgeDragWidth,
      drawerEnableOpenDragGesture: drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: endDrawerEnableOpenDragGesture,
      drawerDragStartBehavior: drawerDragStartBehavior,
      drawerBarrierDismissible: drawerBarrierDismissible,
      // Pinned so the body keeps one shape whether or not it extends behind the
      // app bar. Letting it follow appBarFloating restructures the body when the
      // app bar switches between regular and floating, which throws mid-layout
      // if the body hosts an Overlay. The bottom widget lives inside the body
      // rather than the bottomNavigationBar slot, so pinning changes nothing
      // visually.
      extendBody: true,
      extendBodyBehindAppBar: appBarFloating,
      body: StreamSnackbarSurface(
        builder: (context, snackbar) => _StreamScaffoldBody(
          floating: bottomFloating,
          bottom: bottom,
          child: _StreamScaffoldContent(
            accessory: bottomAccessory,
            snackbar: snackbar,
            child: body,
          ),
        ),
      ),
    );
  }
}

// Layout slot identifiers used by the body and content delegates.
enum _Slot { body, bottom, accessory, snackbar }

// Custom BoxConstraints that carries the measured bottomHeight so a
// LayoutBuilder inside the body can read it synchronously within the same
// layout pass.
//
// == and hashCode are overridden to trigger a child re-layout whenever
// bottomHeight changes, even when the outer size constraints are unchanged.
class _BodyBoxConstraints extends BoxConstraints {
  const _BodyBoxConstraints({
    super.minWidth,
    super.maxWidth,
    super.minHeight,
    super.maxHeight,
    required this.bottomHeight,
  }) : assert(bottomHeight >= 0, 'bottomHeight must be non-negative');

  // The measured height of the floating bottom slot.
  final double bottomHeight;

  @override
  bool operator ==(Object other) {
    if (super != other) return false;
    return other is _BodyBoxConstraints && other.bottomHeight == bottomHeight;
  }

  @override
  int get hashCode => Object.hash(super.hashCode, bottomHeight);
}

// Measures the floating bottom, then lays the body out at full size annotated
// with the bottom's height via _BodyBoxConstraints, in a single pass.
class _StreamScaffoldBodyDelegate extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final bottomSize = layoutChild(_Slot.bottom, BoxConstraints.loose(size));
    final bottomHeight = bottomSize.height;
    positionChild(_Slot.bottom, Offset(0, size.height - bottomHeight));

    // Tight constraints so a shrink-wrapping body fills the area instead of
    // sizing to its intrinsic extent.
    layoutChild(
      _Slot.body,
      _BodyBoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: size.height,
        bottomHeight: bottomHeight,
      ),
    );
    positionChild(_Slot.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_StreamScaffoldBodyDelegate oldDelegate) => false;
}

// Composes the scaffold body with its optional bottom slot.
//
//  * No bottom -> the body fills the region.
//  * Regular bottom -> the body sits above it in a Column, never in the
//    Scaffold's bottomNavigationBar slot: that slot is not lifted above the
//    on-screen keyboard on Android and would hide a text-input composer behind
//    the IME.
//  * Floating bottom -> the bottom overlaps the body via a CustomMultiChildLayout
//    that measures its height and enlarges the body's MediaQuery padding so
//    scrollables clear it, in a single layout pass.
class _StreamScaffoldBody extends StatelessWidget {
  const _StreamScaffoldBody({
    required this.floating,
    required this.bottom,
    required this.child,
  }) : assert(!floating || bottom != null, 'A floating body requires a bottom widget.');

  final bool floating;
  final Widget? bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!floating) {
      final bottom = this.bottom;
      if (bottom == null) return child;

      // The docked bottom sits below the body and owns the bottom safe-area
      // inset (it draws over the home indicator). Strip that inset from the body
      // so its scrollables rest on the bottom widget instead of reserving space
      // for the home indicator a second time.
      return Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: child,
            ),
          ),
          bottom,
        ],
      );
    }

    return CustomMultiChildLayout(
      delegate: _StreamScaffoldBodyDelegate(),
      children: [
        LayoutId(
          id: _Slot.body,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottomHeight = constraints is _BodyBoxConstraints ? constraints.bottomHeight : 0.0;

              // Publish the floating bottom bar's height through
              // MediaQuery.padding.bottom so standard scrollables (ListView /
              // GridView) and SafeArea inset their content automatically. The top
              // inset already arrives through MediaQuery.padding.top when the app
              // bar floats, so only the bottom is added here. math.max never
              // shrinks an existing system inset.
              final mediaQuery = MediaQuery.of(context);
              final effectivePadding = mediaQuery.padding.copyWith(
                bottom: math.max(mediaQuery.padding.bottom, bottomHeight),
              );

              return MediaQuery(
                data: mediaQuery.copyWith(padding: effectivePadding),
                child: child,
              );
            },
          ),
        ),
        LayoutId(id: _Slot.bottom, child: bottom!),
      ],
    );
  }
}

// Lays the body out and rests the accessory, then the snackbar, on the body's
// bottom inset.
//
// Always built, even without an accessory or a snackbar, so the body keeps its
// element when one comes and goes.
class _StreamScaffoldContent extends StatelessWidget {
  const _StreamScaffoldContent({
    required this.accessory,
    required this.snackbar,
    required this.child,
  });

  final Widget? accessory;
  final Widget? snackbar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final accessory = this.accessory;
    final snackbar = this.snackbar;

    return CustomMultiChildLayout(
      delegate: _StreamScaffoldContentDelegate(
        bottomInset: MediaQuery.paddingOf(context).bottom,
        accessoryGap: context.streamSpacing.md,
      ),
      children: [
        LayoutId(
          id: _Slot.body,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bottomHeight = constraints is _BodyBoxConstraints ? constraints.bottomHeight : 0.0;

              // Publish the height from the bottom up to the accessory's top
              // through MediaQuery.padding.bottom, so scrollables rest clear of
              // it.
              final mediaQuery = MediaQuery.of(context);
              final effectivePadding = mediaQuery.padding.copyWith(
                bottom: math.max(mediaQuery.padding.bottom, bottomHeight),
              );

              return MediaQuery(
                data: mediaQuery.copyWith(padding: effectivePadding),
                child: child,
              );
            },
          ),
        ),
        if (accessory != null)
          LayoutId(
            id: _Slot.accessory,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: accessory,
            ),
          ),
        if (snackbar != null)
          LayoutId(
            id: _Slot.snackbar,
            // The accessory and snackbar are already placed clear of the
            // vertical insets, so they must not inset themselves a second time.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: snackbar,
            ),
          ),
      ],
    );
  }
}

// Fills the region, rests the accessory on [bottomInset], lays the body out
// within the region's constraints, [accessoryGap] clear of the accessory, and
// stacks the snackbar upwards from the accessory.
class _StreamScaffoldContentDelegate extends MultiChildLayoutDelegate {
  _StreamScaffoldContentDelegate({
    required this.bottomInset,
    required this.accessoryGap,
  });

  final double bottomInset;
  final double accessoryGap;

  // The constraints the region was given, recorded for the body.
  var _constraints = const BoxConstraints();

  @override
  Size getSize(BoxConstraints constraints) {
    _constraints = constraints;
    return super.getSize(constraints);
  }

  @override
  void performLayout(Size size) {
    var accessoryHeight = 0.0;
    if (hasChild(_Slot.accessory)) {
      // Full width, and no taller than the space above the bottom inset.
      final accessoryConstraints = BoxConstraints.tightFor(width: size.width).copyWith(
        maxHeight: math.max(0, size.height - bottomInset),
      );
      accessoryHeight = layoutChild(_Slot.accessory, accessoryConstraints).height;
      positionChild(_Slot.accessory, Offset(0, math.max(0, size.height - bottomInset - accessoryHeight)));
    }

    // The body takes the region's constraints as they came, so a body that
    // shrink-wraps does so exactly as it would without the other slots.
    final bodyConstraints = _BodyBoxConstraints(
      minWidth: _constraints.minWidth,
      maxWidth: size.width,
      minHeight: _constraints.minHeight,
      maxHeight: size.height,
      // An accessory with no height adds no gap either.
      bottomHeight: bottomInset + accessoryHeight + (accessoryHeight > 0 ? accessoryGap : 0),
    );
    layoutChild(_Slot.body, bodyConstraints);
    positionChild(_Slot.body, Offset.zero);

    if (!hasChild(_Slot.snackbar)) return;
    final snackbarSize = layoutChild(_Slot.snackbar, BoxConstraints.tightFor(width: size.width));
    final snackbarTop = size.height - bottomInset - accessoryHeight - snackbarSize.height;
    positionChild(_Slot.snackbar, Offset(0, snackbarTop));

    assert(() {
      // An empty snackbar slot has no height and never shows.
      if (snackbarSize.height == 0 || snackbarTop >= 0) return true;
      throw FlutterError.fromParts([
        ErrorSummary('StreamSnackbar presented off screen.'),
        ErrorDescription(
          'A snackbar shown in a StreamScaffold rests above its bottom and '
          'bottom accessory, but they leave no room for it: its top edge would '
          'sit at ${snackbarTop.toStringAsFixed(1)}, above the top of the '
          'scaffold body.',
        ),
        ErrorHint(
          'Consider making the bottom or the bottom accessory shorter, or giving '
          'the StreamScaffold more height.',
        ),
      ]);
    }());
  }

  @override
  bool shouldRelayout(_StreamScaffoldContentDelegate oldDelegate) {
    return bottomInset != oldDelegate.bottomInset || accessoryGap != oldDelegate.accessoryGap;
  }
}
