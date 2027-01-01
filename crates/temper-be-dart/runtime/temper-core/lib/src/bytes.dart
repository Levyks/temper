import 'dart:convert';
import 'dart:typed_data';

import 'errors.dart';
import 'numbers.dart';

// A Temper `Bytes` is a `Uint8List` that generated code never changes:
// one from host code is copied where it comes in, and one given to host
// code where it goes out.

@pragma('vm:prefer-inline')
void _check(int offset, int size, int length) {
  if (offset < 0 || offset > length - size) _outside(offset, length);
}

/// Panics for the first byte outside that a read or write would touch.
Never _outside(int offset, int length) =>
    indexOutOfBounds(offset < 0 || offset > length ? offset : length, length);

void _range(int value, int least, int most, String width) {
  if (value < least || value > most) {
    panic('value $value out of range for $width');
  }
}

// Every NaN is written as the same one.
void _putFloat32(ByteData to, int at, double value, Endian endian) =>
    value.isNaN
        ? to.setUint32(at, 0x7FC00000, endian)
        : to.setFloat32(at, value, endian);

void _putFloat64(ByteData to, int at, double value, Endian endian) {
  if (value.isNaN) {
    final big = endian == Endian.big;
    to.setUint32(big ? at : at + 4, 0x7FF80000, endian);
    to.setUint32(big ? at + 4 : at, 0, endian);
  } else {
    to.setFloat64(at, value, endian);
  }
}

/// A constant's bytes, from pairs of hex digits.
Uint8List bytesFromHex(String hex) {
  final bytes = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = int.parse(hex.substring(2 * i, 2 * i + 2), radix: 16);
  }
  return bytes;
}

Uint8List bytesCopy(Uint8List bytes) => Uint8List.fromList(bytes);

/// A view of part of the bytes, which the bounds clamp.
Uint8List bytesSlice(Uint8List bytes, int begin, int end) {
  final from = begin.clamp(0, bytes.length);
  return Uint8List.sublistView(bytes, from, end.clamp(from, bytes.length));
}

Uint8List bytesConcat(List<Uint8List> parts) {
  var length = 0;
  for (final part in parts) {
    length += part.length;
  }
  final all = Uint8List(length);
  var at = 0;
  for (final part in parts) {
    all.setAll(at, part);
    at += part.length;
  }
  return all;
}

bool bytesEqual(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Uint8List stringToUtf8(String s) => utf8.encode(s);

String stringFromUtf8(Uint8List bytes) {
  try {
    return _decode(bytes, const Utf8Decoder());
  } on FormatException {
    throw InvalidUtf8();
  }
}

String stringFromUtf8Lossy(Uint8List bytes) =>
    _decode(bytes, const Utf8Decoder(allowMalformed: true));

/// Part of bytes known to be UTF-8 as a string.
String fromValidUtf8(Uint8List bytes, int begin, int end) =>
    stringFromUtf8Lossy(Uint8List.sublistView(bytes, begin, end));

/// Decodes, keeping byte order marks at the start, of which Dart's
/// decoder drops one.
String _decode(Uint8List bytes, Utf8Decoder decoder) {
  final marked = bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF;
  final text = decoder.convert(bytes);
  return marked ? '\uFEFF$text' : text;
}

// Reads put bytes together, as making a `ByteData` for each costs more than
// the read does.

@pragma('vm:prefer-inline')
int _u16Be(Uint8List b, int at) => b[at] << 8 | b[at + 1];

@pragma('vm:prefer-inline')
int _u16Le(Uint8List b, int at) => b[at] | b[at + 1] << 8;

@pragma('vm:prefer-inline')
int _u32Be(Uint8List b, int at) =>
    b[at] << 24 | b[at + 1] << 16 | b[at + 2] << 8 | b[at + 3];

@pragma('vm:prefer-inline')
int _u32Le(Uint8List b, int at) =>
    b[at] | b[at + 1] << 8 | b[at + 2] << 16 | b[at + 3] << 24;

// On JavaScript, as near as a number there holds.
@pragma('vm:prefer-inline')
int _i64(int high, int low) => high.toSigned(32) * 0x100000000 + low;

/// Where a float's bits are put, to read it from.
final ByteData _bits = ByteData(8);

double _f32(int bits) => (_bits..setUint32(0, bits)).getFloat32(0);

double _f64(int high, int low) {
  if (isJavaScript) {
    _bits
      ..setUint32(0, high)
      ..setUint32(4, low);
  } else {
    // Written whole, as it's read, which processors are faster at.
    _bits.setInt64(0, high << 32 | low);
  }
  return _bits.getFloat64(0);
}

@pragma('vm:prefer-inline')
int bytesGetU8(Uint8List bytes, int offset) {
  _check(offset, 1, bytes.length);
  return bytes[offset];
}

@pragma('vm:prefer-inline')
int bytesGetI8(Uint8List bytes, int offset) {
  _check(offset, 1, bytes.length);
  return bytes[offset].toSigned(8);
}

@pragma('vm:prefer-inline')
int bytesGetU16Be(Uint8List bytes, int offset) {
  _check(offset, 2, bytes.length);
  return _u16Be(bytes, offset);
}

@pragma('vm:prefer-inline')
int bytesGetU16Le(Uint8List bytes, int offset) {
  _check(offset, 2, bytes.length);
  return _u16Le(bytes, offset);
}

@pragma('vm:prefer-inline')
int bytesGetI16Be(Uint8List bytes, int offset) {
  _check(offset, 2, bytes.length);
  return _u16Be(bytes, offset).toSigned(16);
}

@pragma('vm:prefer-inline')
int bytesGetI16Le(Uint8List bytes, int offset) {
  _check(offset, 2, bytes.length);
  return _u16Le(bytes, offset).toSigned(16);
}

@pragma('vm:prefer-inline')
int bytesGetU32Be(Uint8List bytes, int offset) {
  _check(offset, 4, bytes.length);
  return _u32Be(bytes, offset);
}

@pragma('vm:prefer-inline')
int bytesGetU32Le(Uint8List bytes, int offset) {
  _check(offset, 4, bytes.length);
  return _u32Le(bytes, offset);
}

@pragma('vm:prefer-inline')
int bytesGetI32Be(Uint8List bytes, int offset) {
  _check(offset, 4, bytes.length);
  return _u32Be(bytes, offset).toSigned(32);
}

@pragma('vm:prefer-inline')
int bytesGetI32Le(Uint8List bytes, int offset) {
  _check(offset, 4, bytes.length);
  return _u32Le(bytes, offset).toSigned(32);
}

@pragma('vm:prefer-inline')
int bytesGetI64Be(Uint8List bytes, int offset) {
  _check(offset, 8, bytes.length);
  return _i64(_u32Be(bytes, offset), _u32Be(bytes, offset + 4));
}

@pragma('vm:prefer-inline')
int bytesGetI64Le(Uint8List bytes, int offset) {
  _check(offset, 8, bytes.length);
  return _i64(_u32Le(bytes, offset + 4), _u32Le(bytes, offset));
}

@pragma('vm:prefer-inline')
double bytesGetF32Be(Uint8List bytes, int offset) {
  _check(offset, 4, bytes.length);
  return _f32(_u32Be(bytes, offset));
}

@pragma('vm:prefer-inline')
double bytesGetF32Le(Uint8List bytes, int offset) {
  _check(offset, 4, bytes.length);
  return _f32(_u32Le(bytes, offset));
}

@pragma('vm:prefer-inline')
double bytesGetF64Be(Uint8List bytes, int offset) {
  _check(offset, 8, bytes.length);
  return _f64(_u32Be(bytes, offset), _u32Be(bytes, offset + 4));
}

@pragma('vm:prefer-inline')
double bytesGetF64Le(Uint8List bytes, int offset) {
  _check(offset, 8, bytes.length);
  return _f64(_u32Le(bytes, offset + 4), _u32Le(bytes, offset));
}

/// Growing bytes: Temper's `BytesBuilder`.
final class BytesBuilder {
  Uint8List _bytes = Uint8List(16);
  late ByteData _view = ByteData.sublistView(_bytes);
  int _length = 0;

  int get length => _length;

  Uint8List toBytes() => _bytes.sublist(0, _length);

  void append(Uint8List bytes) {
    final at = _reserve(bytes.length);
    _bytes.setAll(at, bytes);
  }

  void appendUtf8(String s) => append(utf8.encode(s));

  /// Makes room for [size] more bytes, giving where they go.
  int _reserve(int size) {
    final at = _length;
    final needed = at + size;
    if (needed > _bytes.length) {
      final doubled = 2 * _bytes.length;
      _bytes = Uint8List(needed > doubled ? needed : doubled)
        ..setRange(0, at, _bytes);
      _view = ByteData.sublistView(_bytes);
    }
    _length = needed;
    return at;
  }

  void appendU8(int value) {
    _range(value, 0x0, 0xFF, 'u8');
    final at = _reserve(1);
    _view.setUint8(at, value);
  }

  void setU8(int offset, int value) {
    _check(offset, 1, _length);
    _range(value, 0x0, 0xFF, 'u8');
    _view.setUint8(offset, value);
  }

  void appendI8(int value) {
    _range(value, -0x80, 0x7F, 'i8');
    final at = _reserve(1);
    _view.setInt8(at, value);
  }

  void setI8(int offset, int value) {
    _check(offset, 1, _length);
    _range(value, -0x80, 0x7F, 'i8');
    _view.setInt8(offset, value);
  }

  void appendU16Be(int value) {
    _range(value, 0x0, 0xFFFF, 'u16');
    final at = _reserve(2);
    _view.setUint16(at, value, Endian.big);
  }

  void setU16Be(int offset, int value) {
    _check(offset, 2, _length);
    _range(value, 0x0, 0xFFFF, 'u16');
    _view.setUint16(offset, value, Endian.big);
  }

  void appendU16Le(int value) {
    _range(value, 0x0, 0xFFFF, 'u16');
    final at = _reserve(2);
    _view.setUint16(at, value, Endian.little);
  }

  void setU16Le(int offset, int value) {
    _check(offset, 2, _length);
    _range(value, 0x0, 0xFFFF, 'u16');
    _view.setUint16(offset, value, Endian.little);
  }

  void appendI16Be(int value) {
    _range(value, -0x8000, 0x7FFF, 'i16');
    final at = _reserve(2);
    _view.setInt16(at, value, Endian.big);
  }

  void setI16Be(int offset, int value) {
    _check(offset, 2, _length);
    _range(value, -0x8000, 0x7FFF, 'i16');
    _view.setInt16(offset, value, Endian.big);
  }

  void appendI16Le(int value) {
    _range(value, -0x8000, 0x7FFF, 'i16');
    final at = _reserve(2);
    _view.setInt16(at, value, Endian.little);
  }

  void setI16Le(int offset, int value) {
    _check(offset, 2, _length);
    _range(value, -0x8000, 0x7FFF, 'i16');
    _view.setInt16(offset, value, Endian.little);
  }

  void appendU32Be(int value) {
    _range(value, 0x0, 0xFFFFFFFF, 'u32');
    final at = _reserve(4);
    _view.setUint32(at, value, Endian.big);
  }

  void setU32Be(int offset, int value) {
    _check(offset, 4, _length);
    _range(value, 0x0, 0xFFFFFFFF, 'u32');
    _view.setUint32(offset, value, Endian.big);
  }

  void appendU32Le(int value) {
    _range(value, 0x0, 0xFFFFFFFF, 'u32');
    final at = _reserve(4);
    _view.setUint32(at, value, Endian.little);
  }

  void setU32Le(int offset, int value) {
    _check(offset, 4, _length);
    _range(value, 0x0, 0xFFFFFFFF, 'u32');
    _view.setUint32(offset, value, Endian.little);
  }

  void appendI32Be(int value) {
    final at = _reserve(4);
    _view.setInt32(at, value, Endian.big);
  }

  void setI32Be(int offset, int value) {
    _check(offset, 4, _length);
    _view.setInt32(offset, value, Endian.big);
  }

  void appendI32Le(int value) {
    final at = _reserve(4);
    _view.setInt32(at, value, Endian.little);
  }

  void setI32Le(int offset, int value) {
    _check(offset, 4, _length);
    _view.setInt32(offset, value, Endian.little);
  }

  void appendI64Be(int value) {
    final at = _reserve(8);
    writeInt64(_view, at, value, Endian.big);
  }

  void setI64Be(int offset, int value) {
    _check(offset, 8, _length);
    writeInt64(_view, offset, value, Endian.big);
  }

  void appendI64Le(int value) {
    final at = _reserve(8);
    writeInt64(_view, at, value, Endian.little);
  }

  void setI64Le(int offset, int value) {
    _check(offset, 8, _length);
    writeInt64(_view, offset, value, Endian.little);
  }

  void appendF32Be(double value) {
    final at = _reserve(4);
    _putFloat32(_view, at, value, Endian.big);
  }

  void setF32Be(int offset, double value) {
    _check(offset, 4, _length);
    _putFloat32(_view, offset, value, Endian.big);
  }

  void appendF32Le(double value) {
    final at = _reserve(4);
    _putFloat32(_view, at, value, Endian.little);
  }

  void setF32Le(int offset, double value) {
    _check(offset, 4, _length);
    _putFloat32(_view, offset, value, Endian.little);
  }

  void appendF64Be(double value) {
    final at = _reserve(8);
    _putFloat64(_view, at, value, Endian.big);
  }

  void setF64Be(int offset, double value) {
    _check(offset, 8, _length);
    _putFloat64(_view, offset, value, Endian.big);
  }

  void appendF64Le(double value) {
    final at = _reserve(8);
    _putFloat64(_view, at, value, Endian.little);
  }

  void setF64Le(int offset, double value) {
    _check(offset, 8, _length);
    _putFloat64(_view, offset, value, Endian.little);
  }
}
