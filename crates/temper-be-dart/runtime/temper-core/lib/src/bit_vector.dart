import 'dart:typed_data';

import 'errors.dart';

/// A growing vector of bits: std's `BitVector`.
final class BitVector {
  BitVector(int capacity)
      : _bytes = Uint8List(capacity <= 0 ? 8 : (capacity + 7) >> 3);

  Uint8List _bytes;

  /// The bit at [index]; false past either end.
  bool operator [](int index) {
    final at = index >> 3;
    return index >= 0 &&
        at < _bytes.length &&
        _bytes[at] & (1 << (index & 7)) != 0;
  }

  /// Sets the bit at [index], growing for a true one past the end.
  void operator []=(int index, bool bit) {
    if (index < 0) indexOutOfBounds(index, 0);
    final at = index >> 3;
    if (at >= _bytes.length) {
      if (!bit) return;
      final grown = _bytes.length * 2;
      _bytes = Uint8List(grown > at ? grown : at + 1)..setAll(0, _bytes);
    }
    final mask = 1 << (index & 7);
    _bytes[at] = bit ? _bytes[at] | mask : _bytes[at] & ~mask;
  }
}
