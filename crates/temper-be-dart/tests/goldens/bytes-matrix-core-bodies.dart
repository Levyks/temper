// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;

int float64ToFloat32Bits(double float64) {
  if (float64.compareTo(double.nan) == 0) {
    return 2143289344;
  }
  var sign = 0;
  double a = float64;
  if (a.compareTo(0.0) < 0) {
    sign = (-2147483647 - 1).toSigned(32);
    a = -a;
  }
  final p1 = 2.0;
  final double p2 = p1 * p1;
  final double p4 = p2 * p2;
  final double p8 = p4 * p4;
  final double p16 = p8 * p8;
  final double p32 = p16 * p16;
  final double p64 = p32 * p32;
  final double p128 = p64 * p64;
  if (a.compareTo(p128) >= 0) {
    return (sign | 2139095040).toSigned(32);
  }
  final double whole = p32 * p16 * p4;
  if ((a * p128).compareTo(p2) < 0) {
    final double units = a * p128 * p16 * p4 * p1;
    return (sign | temper.float64ToInt32Unsafe(units + whole - whole)).toSigned(32);
  }
  final h1 = 0.5;
  final double h2 = h1 * h1;
  final double h4 = h2 * h2;
  final double h8 = h4 * h4;
  final double h16 = h8 * h8;
  final double h32 = h16 * h16;
  final double h64 = h32 * h32;
  final double h128 = h64 * h64;
  double m = a * p128 * h2;
  var exponent = -126.0;
  if (m.compareTo(p128) >= 0) {
    m = m * h128;
    exponent = exponent + 128.0;
  }
  if (m.compareTo(p64) >= 0) {
    m = m * h64;
    exponent = exponent + 64.0;
  }
  if (m.compareTo(p32) >= 0) {
    m = m * h32;
    exponent = exponent + 32.0;
  }
  if (m.compareTo(p16) >= 0) {
    m = m * h16;
    exponent = exponent + 16.0;
  }
  if (m.compareTo(p8) >= 0) {
    m = m * h8;
    exponent = exponent + 8.0;
  }
  if (m.compareTo(p4) >= 0) {
    m = m * h4;
    exponent = exponent + 4.0;
  }
  if (m.compareTo(p2) >= 0) {
    m = m * h2;
    exponent = exponent + 2.0;
  }
  if (m.compareTo(p1) >= 0) {
    m = m * h1;
    exponent = exponent + 1.0;
  }
  final double unit = p16 * p4 * p2 * p1;
  final double significand = m * unit + whole - whole;
  return (sign | temper.float64ToInt32Unsafe(
    (exponent + 126.0) * unit + significand,
  )).toSigned(32);
}

void bytesBuilderAppendF32Be(temper.BytesBuilder bytesBuilder, double value) {
  bytesBuilder.appendI32Be(float64ToFloat32Bits(value));
}

void bytesBuilderAppendF32Le(temper.BytesBuilder bytesBuilder, double value) {
  bytesBuilder.appendI32Le(float64ToFloat32Bits(value));
}

double float64FromFloat32Bits(int bits) {
  final int exponent = (bits >> 23).toSigned(32) & 255;
  final double fraction = (bits & 8388607).toDouble();
  double magnitude = double.infinity;
  if (exponent == 255 && fraction.compareTo(0.0) != 0) {
    return double.nan;
  }
  if (exponent != 255) {
    final p1 = 2.0;
    final double p2 = p1 * p1;
    final double p4 = p2 * p2;
    final double p8 = p4 * p4;
    final double p16 = p8 * p8;
    final double p32 = p16 * p16;
    final double p64 = p32 * p32;
    final double p128 = p64 * p64;
    final h1 = 0.5;
    final double h4 = h1 * h1 * h1 * h1;
    final double h16 = h4 * h4 * h4 * h4;
    final double h128 = h16 * h16 * h16 * h16 * h16 * h16 * h16 * h16;
    int scale = exponent;
    magnitude = fraction;
    if (exponent != 0) {
      magnitude = fraction + p16 * p4 * p2 * p1;
      scale = (scale - 1).toSigned(32);
    }
    magnitude = magnitude * (h128 * h16 * h4 * h1);
    if (scale >= 128) {
      magnitude = magnitude * p128;
      scale = (scale - 128).toSigned(32);
    }
    if (scale >= 64) {
      magnitude = magnitude * p64;
      scale = (scale - 64).toSigned(32);
    }
    if (scale >= 32) {
      magnitude = magnitude * p32;
      scale = (scale - 32).toSigned(32);
    }
    if (scale >= 16) {
      magnitude = magnitude * p16;
      scale = (scale - 16).toSigned(32);
    }
    if (scale >= 8) {
      magnitude = magnitude * p8;
      scale = (scale - 8).toSigned(32);
    }
    if (scale >= 4) {
      magnitude = magnitude * p4;
      scale = (scale - 4).toSigned(32);
    }
    if (scale >= 2) {
      magnitude = magnitude * p2;
      scale = (scale - 2).toSigned(32);
    }
    if (scale >= 1) {
      magnitude = magnitude * p1;
    }
  }
  if (bits < 0) {
    return -magnitude;
  } else {
    return magnitude;
  }
}

double bytesGetF32Be(Uint8List bytes, int offset) =>
    float64FromFloat32Bits(temper.bytesGetI32Be(bytes, offset));

double bytesGetF32Le(Uint8List bytes, int offset) =>
    float64FromFloat32Bits(temper.bytesGetI32Le(bytes, offset));

int utf8SequenceLength(Uint8List bytes, int at) {
  final int lead = temper.bytesGetU8(bytes, at);
  if (lead < 128) {
    return 1;
  }
  int length;
  var low = 128;
  var high = 191;
  if (194 <= lead && lead <= 223) {
    length = 2;
  } else if (224 <= lead && lead <= 239) {
    length = 3;
    if (lead == 224) {
      low = 160;
    } else if (lead == 237) {
      high = 159;
    }
  } else if (240 <= lead && lead <= 244) {
    length = 4;
    if (lead == 240) {
      low = 144;
    } else if (lead == 244) {
      high = 143;
    }
  } else {
    return -1;
  }
  final int available = (bytes.length - at).toSigned(32);
  if (available < 2) {
    return -1;
  }
  final int second = temper.bytesGetU8(bytes, (at + 1).toSigned(32));
  if (second < low || second > high) {
    return -1;
  }
  if (length == 2) {
    return 2;
  }
  if (available < 3) {
    return -2;
  }
  final int third = temper.bytesGetU8(bytes, (at + 2).toSigned(32));
  if (third < 128 || third > 191) {
    return -2;
  }
  if (length == 3) {
    return 3;
  }
  if (available < 4) {
    return -3;
  }
  final int fourth = temper.bytesGetU8(bytes, (at + 3).toSigned(32));
  if (fourth < 128 || fourth > 191) {
    return -3;
  }
  return 4;
}

int utf8ValidUntil(Uint8List bytes, int begin) {
  final int end = bytes.length;
  int at = begin;
  while (at < end) {
    if (temper.bytesGetU8(bytes, at) < 128) {
      at = (at + 1).toSigned(32);
    } else {
      final int length = utf8SequenceLength(bytes, at);
      if (length < 0) {
        return at;
      }
      at = (at + length).toSigned(32);
    }
  }
  return end;
}

/// Throws a [temper.InvalidUtf8].
String stringFromUtf8(Uint8List bytes) {
  final int end = bytes.length;
  if (utf8ValidUntil(bytes, 0) < end) {
    throw temper.InvalidUtf8();
  }
  return temper.fromValidUtf8(bytes, 0, end);
}

double float64RoundToFloat32(double float64) =>
    float64FromFloat32Bits(float64ToFloat32Bits(float64));

String toHex(Uint8List b) {
  final out = StringBuffer();
  var i = 0;
  while (i < b.length) {
    final int v = temper.bytesGetU8(b, i);
    if (v < 16) {
      out.write('0');
    }
    out.write(temper.intToString(v, 16));
    i = (i + 1).toSigned(32);
  }
  return out.toString();
}

Uint8List written(void Function(temper.BytesBuilder item) f) {
  final b = temper.BytesBuilder();
  f(b);
  return b.toBytes();
}

final List<int> u8s = const <int>[0, 1, 127, 128, 255];
final List<int> i8s = const <int>[-128, -1, 0, 1, 127];
final List<int> u16s = const <int>[0, 1, 4660, 32767, 32768, 65535];
final List<int> i16s = const <int>[-32768, -1, 0, 1, 32767];
late final List<int> _i32s;

List<int> get i32s {
  $init();
  return _i32s;
}

final List<int> u32s = const <int>[0, 1, 305419896, 2147483648, 4294967295];
late final List<int> _i64s;

List<int> get i64s {
  $init();
  return _i64s;
}

late final List<double> _f32s;

List<double> get f32s {
  $init();
  return _f32s;
}

late final List<double> _f64s;

List<double> get f64s {
  $init();
  return _f64s;
}

const String text = 'A\u{0}\u{7F}\u{80}߿ࠀ퟿�￿𐀀􏿿';
late final Uint8List _g6;

Uint8List get g6 {
  $init();
  return _g6;
}

late final Uint8List _g7;

Uint8List get g7 {
  $init();
  return _g7;
}

late final List<double> _edges;

List<double> get edges {
  $init();
  return _edges;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final Uint8List bytes = temper.bytesFromHex('00017f80ff80ff00017f');
  final Uint8List bytes2 =
      temper.bytesFromHex('0000000000010100123434127fffff7f80000080ffffffff');
  final Uint8List bytes3 =
      temper.bytesFromHex('80000080ffffffff00000000000101007fffff7f');
  final Uint8List bytes4 = temper.bytesFromHex(
    '8000000000000080ffffffffffffffff0000000000000000000000010100000012345678785634127fffffffffffff7f',
  );
  final Uint8List bytes5 = temper.bytesFromHex(
    '0000000000000000000000010100000012345678785634128000000000000080ffffffffffffffff',
  );
  final Uint8List bytes6 = temper.bytesFromHex(
    '8000000000000000000000000000008080000000000000000000000000000080ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff000000000000000000000000000000000000000000000000000000000000000000000000000000010100000000000000000000000000000101000000000000000123456789abcdefefcdab89674523010123456789abcdefefcdab89674523017fffffffffffffffffffffffffffff7f7fffffffffffffffffffffffffffff7f',
  );
  final Uint8List bytes7 = temper.bytesFromHex(
    '000000000000000080000000000000803f8000000000803fbfc000000000c0bf3eaaaaababaaaa3e7f7fffffffff7f7f008000000000800000000001010000007f8000000000807fff800000000080ff7fc000000000c07f',
  );
  final Uint8List bytes8 = temper.bytesFromHex(
    '00000000000000000000000000000000800000000000000000000000000000803ff0000000000000000000000000f03fbff8000000000000000000000000f8bf3fd5555555555555555555555555d53f7fefffffffffffffffffffffffffef7f00100000000000000000000000001000000000000000000101000000000000007ff0000000000000000000000000f07ffff0000000000000000000000000f0ff7ff8000000000000000000000000f87f',
  );
  final Uint8List bytes9 = temper.bytesFromHex(
    '41007fc280dfbfe0a080ed9fbfee8080efbfbdefbfbff0908080f48fbfbf',
  );
  final int int32Min = (-2147483647 - 1).toSigned(32);
  final int int64Min = temper.int64(-2147483648, 1) - 1;
  final two = 2.0;
  _i32s = temper.listOf(<int>[int32Min, -1, 0, 1, 305419896, 2147483647]);
  _i64s = temper.listOf(
    <int>[
      int64Min,
      -1,
      0,
      1,
      temper.int64(19088743, 2309737967),
      temper.int64(2147483647, 4294967295),
    ],
  );
  _f32s = temper.listOf(
    <double>[
      0.0,
      -0.0,
      1.0,
      -1.5,
      0.3333333333333333,
      (two - temper.float64Pow(two, -23.0)) * temper.float64Pow(two, 127.0),
      temper.float64Pow(two, -126.0),
      temper.float64Pow(two, -149.0),
      double.infinity,
      -double.infinity,
      double.nan,
    ],
  );
  _f64s = temper.listOf(
    <double>[
      0.0,
      -0.0,
      1.0,
      -1.5,
      0.3333333333333333,
      (two - temper.float64Pow(two, -52.0)) * temper.float64Pow(two, 1023.0),
      temper.float64Pow(two, -1022.0),
      temper.float64Pow(two, -1074.0),
      double.infinity,
      -double.infinity,
      double.nan,
    ],
  );
  final List<Uint8List> groups = temper.listOf(
    <Uint8List>[
      written((temper.BytesBuilder b) {
        {
          final int length = u8s.length;
          var i = 0;
          while (i < length) {
            final int v = temper.listGet(u8s, i);
            i = (i + 1).toSigned(32);
            b.appendU8(v);
          }
        }
        {
          final int length = i8s.length;
          var i = 0;
          while (i < length) {
            final int v = temper.listGet(i8s, i);
            i = (i + 1).toSigned(32);
            b.appendI8(v);
          }
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = u16s.length;
        var i = 0;
        while (i < length) {
          final int v = temper.listGet(u16s, i);
          i = (i + 1).toSigned(32);
          b.appendU16Be(v);
          b.appendU16Le(v);
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = i16s.length;
        var i = 0;
        while (i < length) {
          final int v = temper.listGet(i16s, i);
          i = (i + 1).toSigned(32);
          b.appendI16Be(v);
          b.appendI16Le(v);
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = _i32s.length;
        var i = 0;
        while (i < length) {
          final int v = temper.listGet(_i32s, i);
          i = (i + 1).toSigned(32);
          b.appendI32Be(v);
          b.appendI32Le(v);
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = u32s.length;
        var i = 0;
        while (i < length) {
          final int v = temper.listGet(u32s, i);
          i = (i + 1).toSigned(32);
          b.appendU32Be(v);
          b.appendU32Le(v);
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = _i64s.length;
        var i = 0;
        while (i < length) {
          final int v = temper.listGet(_i64s, i);
          i = (i + 1).toSigned(32);
          b.appendI64Be(v);
          b.appendI64Le(v);
          b.appendI64Be(v);
          b.appendI64Le(v);
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = _f32s.length;
        var i = 0;
        while (i < length) {
          final double v = temper.listGet(_f32s, i);
          i = (i + 1).toSigned(32);
          bytesBuilderAppendF32Be(b, v);
          bytesBuilderAppendF32Le(b, v);
        }
      }),
      written((temper.BytesBuilder b) {
        final int length = _f64s.length;
        var i = 0;
        while (i < length) {
          final double v = temper.listGet(_f64s, i);
          i = (i + 1).toSigned(32);
          b.appendF64Be(v);
          b.appendF64Le(v);
        }
      }),
      written((temper.BytesBuilder b) => b.appendUtf8(text)),
    ],
  );
  {
    final int length = groups.length;
    var i2 = 0;
    while (i2 < length) {
      final Uint8List g = temper.listGet(groups, i2);
      i2 = (i2 + 1).toSigned(32);
      print(toHex(g));
    }
  }
  final List<Uint8List> goldens = temper.listOf(
    <Uint8List>[
      bytes,
      bytes2,
      bytes3,
      bytes4,
      bytes5,
      bytes6,
      bytes7,
      bytes8,
      bytes9,
    ],
  );
  var same = true;
  {
    var i = 0;
    while (i < groups.length) {
      same = same &&
          temper.bytesEqual(temper.listGet(groups, i), temper.listGet(goldens, i));
      i = (i + 1).toSigned(32);
    }
  }
  print('same $same');
  final line = StringBuffer();
  final Uint8List g0 = temper.listGet(goldens, 0);
  {
    var at = 0;
    while (at < 5) {
      line.write(' ${temper.bytesGetU8(g0, at)}');
      at = (at + 1).toSigned(32);
    }
  }
  var at2 = 5;
  while (at2 < 10) {
    line.write(' ${temper.bytesGetI8(g0, at2)}');
    at2 = (at2 + 1).toSigned(32);
  }
  print('u8 i8:${line.toString()}');
  final Uint8List g1 = temper.listGet(goldens, 1);
  final u16Line = StringBuffer();
  var at3 = 0;
  while (at3 < g1.length) {
    u16Line.write(
      ' ${temper.bytesGetU16Be(g1, at3)}/${temper.bytesGetU16Le(g1, (at3 + 2).toSigned(32))}',
    );
    at3 = (at3 + 4).toSigned(32);
  }
  print('u16:${u16Line.toString()}');
  final Uint8List g2 = temper.listGet(goldens, 2);
  final i16Line = StringBuffer();
  var at4 = 0;
  while (at4 < g2.length) {
    i16Line.write(
      ' ${temper.bytesGetI16Be(g2, at4)}/${temper.bytesGetI16Le(g2, (at4 + 2).toSigned(32))}',
    );
    at4 = (at4 + 4).toSigned(32);
  }
  print('i16:${i16Line.toString()}');
  final Uint8List g3 = temper.listGet(goldens, 3);
  final i32Line = StringBuffer();
  var at5 = 0;
  while (at5 < g3.length) {
    i32Line.write(
      ' ${temper.bytesGetI32Be(g3, at5)}/${temper.bytesGetI32Le(g3, (at5 + 4).toSigned(32))}',
    );
    at5 = (at5 + 8).toSigned(32);
  }
  print('i32:${i32Line.toString()}');
  final Uint8List g4 = temper.listGet(goldens, 4);
  final u32Line = StringBuffer();
  var at6 = 0;
  while (at6 < g4.length) {
    u32Line.write(
      ' ${temper.bytesGetU32Be(g4, at6)}/${temper.bytesGetU32Le(g4, (at6 + 4).toSigned(32))}',
    );
    at6 = (at6 + 8).toSigned(32);
  }
  print('u32:${u32Line.toString()}');
  final Uint8List g5 = temper.listGet(goldens, 5);
  final i64Line = StringBuffer();
  var at7 = 0;
  while (at7 < g5.length) {
    i64Line.write(
      ' ${temper.bytesGetI64Be(g5, at7)}/${temper.bytesGetI64Le(g5, (at7 + 8).toSigned(32))}/${temper.bytesGetI64Be(g5, (at7 + 16).toSigned(32))}/${temper.bytesGetI64Le(g5, (at7 + 24).toSigned(32))}',
    );
    at7 = (at7 + 32).toSigned(32);
  }
  print('i64 u64:${i64Line.toString()}');
  _g6 = temper.listGet(goldens, 6);
  final Uint8List f32Back = written((temper.BytesBuilder b) {
    var at = 0;
    while (at < _g6.length) {
      bytesBuilderAppendF32Be(b, bytesGetF32Be(_g6, at));
      bytesBuilderAppendF32Le(b, bytesGetF32Le(_g6, (at + 4).toSigned(32)));
      at = (at + 8).toSigned(32);
    }
  });
  _g7 = temper.listGet(goldens, 7);
  final Uint8List f64Back = written((temper.BytesBuilder b) {
    var at = 0;
    while (at < _g7.length) {
      b.appendF64Be(temper.bytesGetF64Be(_g7, at));
      b.appendF64Le(temper.bytesGetF64Le(_g7, (at + 8).toSigned(32)));
      at = (at + 16).toSigned(32);
    }
  });
  print(
    'f32 ${temper.bytesEqual(f32Back, _g6)} ${temper.float64ToString(bytesGetF32Be(_g6, 16))} ${temper.float64ToString(bytesGetF32Le(_g6, 28))} f64 ${temper.bytesEqual(f64Back, _g7)} ${temper.float64ToString(temper.bytesGetF64Be(_g7, 48))}',
  );
  String decoded;
  try {
    decoded = stringFromUtf8(temper.listGet(goldens, 8));
  } on temper.InvalidUtf8 {
    decoded = 'invalid';
  }
  final codes = StringBuffer();
  var i3 = 0;
  while (temper.stringHasIndex(decoded, i3)) {
    final int c = temper.stringGet(decoded, i3);
    i3 = temper.stringNext(decoded, i3);
    codes.write(' ${temper.intToString(c, 16)}');
  }
  print('utf-8 ${decoded == text}:${codes.toString()}');
  final double largest32 =
      (two - temper.float64Pow(two, -23.0)) * temper.float64Pow(two, 127.0);
  _edges = temper.listOf(
    <double>[
      0.3333333333333333,
      1.0 + temper.float64Pow(two, -24.0),
      1.0 + 3.0 * temper.float64Pow(two, -24.0),
      largest32 + temper.float64Pow(two, 102.0),
      largest32 + temper.float64Pow(two, 103.0),
      -0.0,
      double.infinity,
      -double.infinity,
      double.nan,
    ],
  );
  print(
    toHex(
      written((temper.BytesBuilder b) {
        final int length = _edges.length;
        var i = 0;
        while (i < length) {
          final double x = temper.listGet(_edges, i);
          i = (i + 1).toSigned(32);
          b.appendI32Be(float64ToFloat32Bits(x));
        }
      }),
    ),
  );
  print(
    toHex(
      written((temper.BytesBuilder b) {
        final int length = _edges.length;
        var i = 0;
        while (i < length) {
          final double x = temper.listGet(_edges, i);
          i = (i + 1).toSigned(32);
          b.appendF64Be(float64RoundToFloat32(x));
        }
      }),
    ),
  );
}
