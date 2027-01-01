// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:typed_data' show Uint8List;

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/binary.dart' as binary;

Uint8List bytesOf(List<int> values) {
  final b = temper.BytesBuilder();
  final int length = values.length;
  var i = 0;
  while (i < length) {
    final int v = temper.listGet(values, i);
    i = (i + 1).toSigned(32);
    b.appendU8(v);
  }
  return b.toBytes();
}

String hexError(String text) {
  try {
    return binary.toHex(binary.fromHex(text));
  } on binary.BinaryException catch (e) {
    return temper.errorMessage(e);
  }
}

String base64Error(String text) {
  try {
    return binary.toHex(binary.fromBase64(text));
  } on binary.BinaryException catch (e) {
    return temper.errorMessage(e);
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  {
    var n = 0;
    while (n <= 6) {
      final Uint8List bytes =
          temper.bytesSlice(temper.stringToUtf8('foobar'), 0, n);
      final String base64 = binary.toBase64(bytes);
      Uint8List back;
      try {
        back = binary.fromBase64(base64);
      } on binary.BinaryException {
        back = bytesOf(const <int>[238]);
      }
      final String digits = binary.toHex(bytes);
      Uint8List again;
      try {
        again = binary.fromHex(digits);
      } on binary.BinaryException {
        again = bytesOf(const <int>[238]);
      }
      print(
        '[$base64] [$digits] ${temper.bytesEqual(back, bytes)} ${temper.bytesEqual(again, bytes)}',
      );
      n = (n + 1).toSigned(32);
    }
  }
  final Uint8List foobar = temper.stringToUtf8('foobar');
  Uint8List upper;
  try {
    upper = binary.fromHex('666F6F626172');
  } on binary.BinaryException {
    upper = bytesOf(const <int>[]);
  }
  print('${temper.bytesEqual(upper, foobar)}');
  final List<String> list = const <String>[
    'Zm9v YmFy',
    'Zg=',
    'Zg===',
    'Zm9vYg==Zg==',
    'Zh==',
    'Zm8_',
    'Z',
  ];
  final int length = list.length;
  var i3 = 0;
  while (i3 < length) {
    final String text = temper.listGet(list, i3);
    i3 = (i3 + 1).toSigned(32);
    Uint8List t1;
    try {
      t1 = binary.fromBase64(text);
    } on binary.BinaryException {
      t1 = bytesOf(const <int>[]);
    }
    print('$text: ${t1.length}');
  }
  final Uint8List ff = bytesOf(const <int>[255, 254]);
  Uint8List urlDecoded;
  try {
    urlDecoded = binary.fromBase64Url('__4');
  } on binary.BinaryException {
    urlDecoded = bytesOf(const <int>[]);
  }
  Uint8List urlPadded;
  try {
    urlPadded = binary.fromBase64Url('__4=');
  } on binary.BinaryException {
    urlPadded = bytesOf(const <int>[]);
  }
  print(
    '${binary.toBase64(ff)} ${binary.toBase64Url(ff)} ${binary.toHex(urlDecoded)} ${urlPadded.length}',
  );
  Uint8List odd;
  try {
    odd = binary.fromHex('abc');
  } on binary.BinaryException {
    odd = bytesOf(const <int>[]);
  }
  Uint8List spaced;
  try {
    spaced = binary.fromHex('ab cd');
  } on binary.BinaryException {
    spaced = bytesOf(const <int>[]);
  }
  Uint8List mixed;
  try {
    mixed = binary.fromHex('ABcd');
  } on binary.BinaryException {
    mixed = bytesOf(const <int>[]);
  }
  print('${odd.length} ${spaced.length} ${binary.toHex(mixed)}');
  final out = temper.BytesBuilder();
  binary.appendUleb128(out, 624485);
  binary.appendUleb128(out, 150);
  binary.appendUleb128(out, -1);
  final List<int> list2 = const <int>[0, -1, 1, -2, 2147483647, -2147483648];
  final int length2 = list2.length;
  var i4 = 0;
  while (i4 < length2) {
    final int v = temper.listGet(list2, i4);
    i4 = (i4 + 1).toSigned(32);
    binary.appendZigzag(out, v);
  }
  final Uint8List varints = out.toBytes();
  print(binary.toHex(varints));
  final reader = binary.BytesReader(varints);
  int t2;
  try {
    t2 = reader.readUleb128();
  } on binary.BinaryException {
    t2 = -9;
  }
  final value = '$t2 ';
  int t3;
  try {
    t3 = reader.readUleb128();
  } on binary.BinaryException {
    t3 = -9;
  }
  final string = '$value$t3 ';
  int t4;
  try {
    t4 = reader.readUleb128();
  } on binary.BinaryException {
    t4 = -9;
  }
  print('$string${binary.toUnsignedString(t4)} ${reader.position}');
  final zigzags = StringBuffer();
  var i = 0;
  while (i < 6) {
    int t5;
    try {
      t5 = reader.readZigzag();
    } on binary.BinaryException {
      t5 = -9;
    }
    zigzags.write(' $t5');
    i = (i + 1).toSigned(32);
  }
  print('zigzag:${zigzags.toString()} ${reader.remaining}');
  print(
    '${binary.zigzagEncode(2147483647)} ${binary.zigzagEncode(-2147483648)} ${binary.zigzagDecode(4294967295)}',
  );
  final sixtyFiveBits = temper.BytesBuilder();
  var i2 = 0;
  while (i2 < 9) {
    sixtyFiveBits.appendU8(128);
    i2 = (i2 + 1).toSigned(32);
  }
  sixtyFiveBits.appendU8(2);
  final tooLong = binary.BytesReader(sixtyFiveBits.toBytes());
  final truncated = binary.BytesReader(bytesOf(const <int>[1, 229, 142]), 1);
  int t6;
  try {
    t6 = tooLong.readUleb128();
  } on binary.BinaryException {
    t6 = -9;
  }
  final string2 = '$t6 ${tooLong.position} ';
  int t7;
  try {
    t7 = truncated.readUleb128();
  } on binary.BinaryException {
    t7 = -9;
  }
  print('$string2$t7 ${truncated.position}');
  final r = binary.BytesReader(bytesOf(const <int>[1, 2, 3, 4, 5]));
  int t8;
  try {
    t8 = r.readU16Be();
  } on binary.Truncated {
    t8 = -1;
  }
  final string5 = '$t8 ';
  int t9;
  try {
    t9 = r.readU16Le();
  } on binary.Truncated {
    t9 = -1;
  }
  final string4 = '$string5$t9 ';
  int t10;
  try {
    t10 = r.readU16Be();
  } on binary.Truncated {
    t10 = -1;
  }
  final string3 = '$string4$t10 ${r.position} ${r.remaining} ';
  Uint8List t11;
  try {
    t11 = r.readBytes(1);
  } on binary.Truncated {
    t11 = bytesOf(const <int>[]);
  }
  print('$string3${binary.toHex(t11)} ${r.remaining}');
  final past = binary.BytesReader(bytesOf(const <int>[1]), 5);
  int t12;
  try {
    t12 = past.readU8();
  } on binary.Truncated {
    t12 = -1;
  }
  print('$t12 ${past.position} ${past.remaining}');
  print('abc: ${hexError('abc')}');
  print('ab cd: ${hexError('ab cd')}');
  final List<String> list3 = const <String>[
    'Zm9v YmFy',
    'Z',
    'Zg',
    'Zg=',
    'Zg===',
    'Zm9v=',
    'Zg==Zg==',
    'Zh==',
    'Zm9=',
  ];
  final int length3 = list3.length;
  var i5 = 0;
  while (i5 < length3) {
    final String text2 = temper.listGet(list3, i5);
    i5 = (i5 + 1).toSigned(32);
    print('$text2: ${base64Error(text2)}');
  }
  String t13;
  try {
    t13 = binary.toHex(binary.fromBase64Url('Zg=='));
  } on binary.BinaryException catch (e) {
    t13 = temper.errorMessage(e);
  }
  print('Zg== as URL: $t13');
  final short = binary.BytesReader(bytesOf(const <int>[1, 2, 3, 128]));
  int before;
  try {
    before = short.readU8();
  } on binary.Truncated catch (failure) {
    temper.panic('panic', failure);
  }
  String reading;
  try {
    reading = '${short.readU32Be()}';
  } on binary.Truncated catch (e2) {
    reading = '${temper.errorMessage(e2)}, ${e2.needed} - ${e2.available}';
  }
  print('$reading, at ${short.position}');
  try {
    short.skip(2);
  } on binary.Truncated catch (failure2) {
    temper.panic('panic', failure2);
  }
  String varint;
  try {
    varint = '${short.readUleb128()}';
  } on binary.BinaryException catch (e3) {
    varint = e3 is binary.Truncated
        ? 'cut short: ${temper.errorMessage(e3)}'
        : temper.errorMessage(e3);
  }
  print('$varint, at ${short.position}');
  String t14;
  try {
    t14 = '${tooLong.readZigzag()}';
  } on binary.BinaryException catch (e4) {
    t14 = temper.errorMessage(e4);
  }
  print('$t14, at ${tooLong.position}');
  String t15;
  try {
    t15 = '${past.readU8()}';
  } on binary.Truncated catch (e5) {
    t15 = temper.errorMessage(e5);
  }
  print(t15);
  print(
    '${binary.toUnsignedString(-1)} ${binary.compareUnsigned(-1, 1)} ${binary.compareUnsigned(1, -1)} ${binary.compareUnsigned(-2, -2)}',
  );
  final int tenth = binary.divUnsigned(-1, 10);
  final int lastDigit = binary.remUnsigned(-1, 10);
  final int byHuge = binary.divUnsigned(-1, -2);
  final int smallByHuge = binary.divUnsigned(5, -2);
  print('$tenth $lastDigit $byHuge $smallByHuge');
  final List<int> edges = const <int>[
    0,
    1,
    2,
    9,
    10,
    65535,
    65536,
    2147483646,
    2147483647,
    -2147483648,
    -2147483647,
    -10,
    -2,
    -1,
  ];
  var pairs = 0;
  var wrong = 0;
  final int length4 = edges.length;
  var i6 = 0;
  while (i6 < length4) {
    final int a = temper.listGet(edges, i6);
    i6 = (i6 + 1).toSigned(32);
    final int length5 = edges.length;
    var i7 = 0;
    while (i7 < length5) {
      final int b = temper.listGet(edges, i7);
      i7 = (i7 + 1).toSigned(32);
      final int wideA = binary.toUnsigned64(a);
      final int wideB = binary.toUnsigned64(b);
      final int order = wideA < wideB ? -1 : wideA > wideB ? 1 : 0;
      if (binary.compareUnsigned32(a, b) != order) {
        wrong = (wrong + 1).toSigned(32);
      }
      if (b != 0) {
        final int quotient = binary.divUnsigned32(a, b);
        final int rest = binary.remUnsigned32(a, b);
        if (binary.toUnsigned64(quotient) != temper.int64Div(wideA, wideB)) {
          wrong = (wrong + 1).toSigned(32);
        }
        if (binary.toUnsigned64(rest) != temper.intMod(wideA, wideB)) {
          wrong = (wrong + 1).toSigned(32);
        }
      }
      pairs = (pairs + 1).toSigned(32);
    }
  }
  print('$pairs pairs, $wrong wrong');
  final String shown =
      temper.listJoin(edges, ' ', (int n) => binary.toUnsignedString32(n));
  print(shown);
  print(
    '${binary.divUnsigned32(-1, 10)} ${binary.remUnsigned32(-1, 10)} ${binary.divUnsigned32(-1, -2)} ${binary.divUnsigned32(5, -2)} ${binary.toUnsigned64(-2147483648)}',
  );
}
