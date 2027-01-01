// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;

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

Uint8List built(void Function(temper.BytesBuilder item) f) {
  final b = temper.BytesBuilder();
  f(b);
  return b.toBytes();
}

final int int32Min = (-2147483647 - 1).toSigned(32);
final int int64Min = temper.int64(-2147483648, 1) - 1;
const double two = 2.0;
late final double _largest;

double get largest {
  $init();
  return _largest;
}

String codes(String s) {
  final out = StringBuffer();
  var i = 0;
  while (temper.stringHasIndex(s, i)) {
    final int c = temper.stringGet(s, i);
    i = temper.stringNext(s, i);
    out.write(' ${temper.intToString(c, 16)}');
  }
  return out.toString();
}

Uint8List bad(List<int> values) {
  return built((temper.BytesBuilder b) {
    final int length = values.length;
    var i = 0;
    while (i < length) {
      final int v = temper.listGet(values, i);
      i = (i + 1).toSigned(32);
      b.appendU8(v);
    }
  });
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final Uint8List bytes2 = temper.bytesFromHex('00ff7f');
  final Uint8List bytes3 = temper.bytesFromHex('cafe');
  final Uint8List bytes4 = temper.bytesFromHex(
    '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f404142434445464748494a4b4c4d4e4f505152535455565758595a5b5c5d5e5f606162636465666768696a6b6c6d6e6f707172737475767778797a7b7c7d7e7f808182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9fa0a1a2a3a4a5a6a7a8a9aaabacadaeafb0b1b2b3b4b5b6b7b8b9babbbcbdbebfc0c1c2c3c4c5c6c7c8c9cacbcccdcecfd0d1d2d3d4d5d6d7d8d9dadbdcdddedfe0e1e2e3e4e5e6e7e8e9eaebecedeeeff0f1f2f3f4f5f6f7f8f9fafbfcfdfeff',
  );
  final Uint8List abc = built((temper.BytesBuilder b) {
    b.appendU8(97);
    b.appendU8(98);
    b.appendU8(99);
  });
  final Uint8List same = built((temper.BytesBuilder b) => b.appendUtf8('abc'));
  final Uint8List joined = temper.bytesConcat(
    temper.listOf(
      <Uint8List>[temper.bytesSlice(abc, 0, 1), temper.bytesSlice(abc, 1, 3)],
    ),
  );
  print(
    '${abc.length} ${temper.bytesGetU8(abc, 0)} ${temper.bytesGetU8(abc, 2)} ${toHex(temper.bytesSlice(abc, 1, 9))} [${toHex(temper.bytesSlice(abc, 2, 1))}]',
  );
  print(
    '${temper.bytesEqual(abc, same)} ${temper.bytesEqual(abc, joined)} ${temper.bytesEqual(abc, temper.bytesSlice(abc, 0, 2))} ${!temper.bytesEqual(abc, same)}',
  );
  final Uint8List literal = bytes2;
  print(
    '${temper.bytesEqual(
      literal,
      built((temper.BytesBuilder b) {
        b.appendU8(0);
        b.appendU8(255);
        b.appendU8(127);
      }),
    )} ${toHex(bytes3)}',
  );
  final Uint8List every = bytes4;
  print(
    '${every.length} ${temper.bytesGetU8(every, 0)} ${temper.bytesGetU8(every, 127)} ${temper.bytesGetU8(every, 255)} ${temper.bytesEqual(
      every,
      built((temper.BytesBuilder b) {
        var i = 0;
        while (i < 256) {
          b.appendU8(i);
          i = (i + 1).toSigned(32);
        }
      }),
    )}',
  );
  final b = temper.BytesBuilder();
  b.appendU8(1);
  final Uint8List first = b.toBytes();
  b.setU8(0, 2);
  b.appendU16Be(0);
  b.appendUtf8('hi');
  b.setU16Be(1, (b.length - 3).toSigned(32));
  print('${toHex(first)} ${toHex(b.toBytes())}');
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendU8(0);
        b.appendU8(255);
        b.appendI8(-128);
        b.appendI8(127);
      }),
    ),
  );
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendU16Be(4660);
        b.appendU16Le(4660);
        b.appendU16Le(65535);
      }),
    ),
  );
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendI16Be(-2);
        b.appendI16Le(-32768);
        b.appendI16Be(32767);
      }),
    ),
  );
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendI32Be(int32Min);
        b.appendI32Le(int32Min);
        b.appendI32Be(2147483647);
      }),
    ),
  );
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendU32Be(4294967295);
        b.appendU32Le(16909060);
      }),
    ),
  );
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendI64Be(int64Min);
        b.appendI64Le(temper.int64(2147483647, 4294967295));
      }),
    ),
  );
  print(
    toHex(
      built((temper.BytesBuilder b) {
        b.appendI64Be(-1);
        b.appendI64Le(temper.int64(16909060, 84281096));
      }),
    ),
  );
  final Uint8List w = built((temper.BytesBuilder b) {
    b.appendU8(128);
    b.appendU16Le(65534);
    b.appendU32Be(4294967295);
    b.appendI64Le(int64Min);
    b.appendI64Be(-1);
  });
  print(
    '${temper.bytesGetU8(w, 0)} ${temper.bytesGetI8(w, 0)} ${temper.bytesGetU16Le(w, 1)} ${temper.bytesGetI16Le(w, 1)} ${temper.bytesGetU16Be(w, 1)}',
  );
  print(
    '${temper.bytesGetU32Be(w, 3)} ${temper.bytesGetI32Be(w, 3)} ${temper.bytesGetU32Le(w, 3)}',
  );
  print(
    '${temper.bytesGetI64Le(w, 7)} ${temper.bytesGetI64Be(w, 7)} ${temper.bytesGetI64Be(w, 15)} ${temper.bytesGetI64Le(w, 15)}',
  );
  _largest =
      (two - temper.float64Pow(two, -23.0)) * temper.float64Pow(two, 127.0);
  final Uint8List f32s = built((temper.BytesBuilder b) {
    b.appendF32Be(0.3333333333333333);
    b.appendF32Be(1.0 + temper.float64Pow(two, -24.0));
    b.appendF32Be(1.0 + 3.0 * temper.float64Pow(two, -24.0));
    b.appendF32Be(_largest);
    b.appendF32Be(_largest + temper.float64Pow(two, 102.0));
    b.appendF32Be(_largest + temper.float64Pow(two, 103.0));
    b.appendF32Le(-0.0);
    b.appendF32Be(double.infinity);
    b.appendF32Be(-double.infinity);
    b.appendF32Be(double.nan);
  });
  {
    var i = 0;
    while (i < f32s.length) {
      print(toHex(temper.bytesSlice(f32s, i, (i + 4).toSigned(32))));
      i = (i + 4).toSigned(32);
    }
  }
  print(
    '${temper.float64ToString(temper.bytesGetF32Be(f32s, 0))} ${temper.bytesGetF32Be(f32s, 12).compareTo(_largest) == 0} ${temper.float64ToString(temper.bytesGetF32Le(f32s, 24))} ${temper.float64ToString(temper.bytesGetF32Be(f32s, 36))}',
  );
  final Uint8List f64s = built((temper.BytesBuilder b) {
    b.appendF64Be(1.5);
    b.appendF64Le(-0.0);
    b.appendF64Be(double.nan);
  });
  print(toHex(f64s));
  print(
    '${temper.float64ToString(temper.bytesGetF64Be(f64s, 0))} ${temper.float64ToString(temper.bytesGetF64Le(f64s, 8))} ${temper.float64ToString(temper.bytesGetF64Be(f64s, 16))}',
  );
  final text = 'Aé€😀';
  final Uint8List utf8 = temper.stringToUtf8(text);
  final string = '${toHex(utf8)} ';
  String t1;
  try {
    t1 = temper.stringFromUtf8(utf8);
  } on temper.InvalidUtf8 {
    t1 = 'invalid';
  }
  print('$string${t1 == text}');
  final List<List<int>> list = const <List<int>>[
    <int>[192, 175],
    <int>[237, 160, 128],
    <int>[244, 144, 128, 128],
    <int>[226, 130],
  ];
  final int length = list.length;
  var i2 = 0;
  while (i2 < length) {
    final List<int> input = temper.listGet(list, i2);
    i2 = (i2 + 1).toSigned(32);
    final Uint8List bytes = bad(input);
    final value = '${toHex(bytes)}: ';
    String t2;
    try {
      t2 = temper.stringFromUtf8(bytes);
    } on temper.InvalidUtf8 {
      t2 = 'invalid';
    }
    print('$value$t2${codes(temper.stringFromUtf8Lossy(bytes))}');
  }
  final String lossy = temper.stringFromUtf8Lossy(
    bad(const <int>[225, 128, 226, 240, 145, 146, 241, 191, 65]),
  );
  print('lossy:${codes(lossy)}');
  final bothBad = temper.BytesBuilder();
  bothBad.appendU8(0);
  bothBad.setU8(5, 300);
}
