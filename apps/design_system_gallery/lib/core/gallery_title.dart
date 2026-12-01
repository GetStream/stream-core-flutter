import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The gallery's title, shown in the browser tab and app switcher.
const kGalleryTitle = 'Stream Design System';

/// A binding that keeps the app's title on [kGalleryTitle].
///
/// Widgetbook's own `MaterialApp` has the title 'Widgetbook' hardcoded. Putting
/// the gallery's title back after it is set isn't enough on the web: Chrome
/// keeps a title per history entry, and when Widgetbook's router updates the
/// URL around that change, the tab keeps showing 'Widgetbook' even though
/// `document.title` is correct. So this binding rewrites the label of every
/// title change before it reaches the platform, and the title never changes.
class GalleryBinding extends WidgetsFlutterBinding {
  GalleryBinding._();

  static GalleryBinding? _instance;

  /// Returns the [GalleryBinding], creating it if needed.
  static GalleryBinding ensureInitialized() => _instance ??= GalleryBinding._();

  @override
  BinaryMessenger createBinaryMessenger() => _TitleMessenger(super.createBinaryMessenger());
}

// Forwards every message to [_inner], rewriting the label of title changes to
// [kGalleryTitle].
class _TitleMessenger extends BinaryMessenger {
  _TitleMessenger(this._inner);

  final BinaryMessenger _inner;

  static const _codec = JSONMethodCodec();
  static const _setTitle = 'SystemChrome.setApplicationSwitcherDescription';

  @override
  Future<ByteData?>? send(String channel, ByteData? message) {
    if (channel == SystemChannels.platform.name && message != null) {
      final call = _codec.decodeMethodCall(message);
      if (call.method == _setTitle) {
        final arguments = {...call.arguments as Map<Object?, Object?>, 'label': kGalleryTitle};
        return _inner.send(channel, _codec.encodeMethodCall(MethodCall(_setTitle, arguments)));
      }
    }
    return _inner.send(channel, message);
  }

  @override
  void setMessageHandler(String channel, MessageHandler? handler) => _inner.setMessageHandler(channel, handler);

  @override
  @Deprecated(
    'Instead of calling this method, use ServicesBinding.instance.channelBuffers.push. '
    'In tests, consider using tester.binding.defaultBinaryMessenger.handlePlatformMessage '
    'or TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage. '
    'This feature was deprecated after v3.9.0-19.0.pre.',
  )
  Future<void> handlePlatformMessage(String channel, ByteData? data, PlatformMessageResponseCallback? callback) =>
      _inner.handlePlatformMessage(channel, data, callback);
}
