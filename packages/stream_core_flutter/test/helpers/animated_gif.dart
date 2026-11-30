import 'dart:typed_data';

/// An animated GIF with a [width] by [height] canvas and [frames] one-pixel
/// frames.
Uint8List animatedGif(int width, int height, {int frames = 2}) {
  final bytes = BytesBuilder()
    ..add('GIF89a'.codeUnits)
    ..add(_uint16(width))
    ..add(_uint16(height))
    ..add([0x80, 0x00, 0x00])
    ..add([0x00, 0x00, 0x00, 0xFF, 0xFF, 0xFF]);

  for (var i = 0; i < frames; i++) {
    bytes
      ..add([0x21, 0xF9, 0x04, 0x00, 0x0A, 0x00, 0x00, 0x00])
      ..add([0x2C, 0x00, 0x00, 0x00, 0x00])
      ..add(_uint16(1))
      ..add(_uint16(1))
      ..add([0x00, 0x02, 0x02, 0x44, 0x01, 0x00]);
  }

  return (bytes..addByte(0x3B)).takeBytes();
}

List<int> _uint16(int value) => [value & 0xFF, value >> 8];
