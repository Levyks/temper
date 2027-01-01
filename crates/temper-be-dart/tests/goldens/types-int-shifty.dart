// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

String insertUnderscores(String hexString) {
  final sb = StringBuffer();
  var idx = 0;
  final int end = hexString.length;
  if (idx.compareTo(end) < 0) {
    final int possibleSign = temper.stringGet(hexString, idx);
    if (possibleSign == 43 || possibleSign == 45) {
      idx = temper.stringNext(hexString, idx);
      temper.appendBetween(sb, hexString, 0, idx);
    }
  }
  final int nFirstGroup =
      temper.stringCountBetween(hexString, idx, end).remainder(4);
  var needsUnderscore = false;
  if (nFirstGroup != 0) {
    final int groupStart = idx;
    var i = 0;
    while (i < nFirstGroup) {
      idx = temper.stringNext(hexString, idx);
      i = (i + 1).toSigned(32);
    }
    temper.appendBetween(sb, hexString, groupStart, idx);
    needsUnderscore = true;
  }
  while (idx.compareTo(end) < 0) {
    final int groupStart = idx;
    idx = temper.stringStep(hexString, idx, 4);
    if (needsUnderscore) {
      sb.write('_');
    }
    temper.appendBetween(sb, hexString, groupStart, idx);
    needsUnderscore = true;
  }
  return sb.toString();
}

String fmt32(int n) => insertUnderscores(temper.intToString(n, 16));

String fmt64(int n) => insertUnderscores(temper.intToString(n, 16));

void and32(int a, int b) {
  final int c = (a & b).toSigned(32);
  print('0x:${fmt32(a)} & ${fmt32(b)} == ${fmt32(c)}');
}

void and64(int a, int b) {
  final int c = temper.int64And(a, b);
  print('0x:${fmt64(a)} & ${fmt64(b)} == ${fmt64(c)}');
}

void or32(int a, int b) {
  final int c = (a | b).toSigned(32);
  print('0x:${fmt32(a)} | ${fmt32(b)} == ${fmt32(c)}');
}

void or64(int a, int b) {
  final int c = temper.int64Or(a, b);
  print('0x:${fmt64(a)} | ${fmt64(b)} == ${fmt64(c)}');
}

void bComp32(int n) {
  print('0x:~${fmt32(n)} == ${fmt32((~n).toSigned(32))}');
}

void bComp64(int n) {
  print('0x:~${fmt64(n)} == ${fmt64(temper.int64Not(n))}');
}

void shl32(int a, int b) {
  final int c = (a << (b & 31)).toSigned(32);
  print('0x:${fmt32(a)} << $b == ${fmt32(c)}');
}

void shl64(int a, int b) {
  final int c = temper.int64Shl(a, b);
  print('0x:${fmt64(a)} << $b == ${fmt64(c)}');
}

void shr32(int a, int b) {
  final int c = (a >> (b & 31)).toSigned(32);
  print('0x:${fmt32(a)} >> $b == ${fmt32(c)}');
}

void shr64(int a, int b) {
  final int c = temper.int64Shr(a, b);
  print('0x:${fmt64(a)} >> $b == ${fmt64(c)}');
}

void uShr32(int a, int b) {
  final int c = (a.toUnsigned(32) >> (b & 31)).toSigned(32);
  print('0x:${fmt32(a)} >>> $b == ${fmt32(c)}');
}

void uShr64(int a, int b) {
  final int c = temper.int64UShr(a, b);
  print('0x:${fmt64(a)} >>> $b == ${fmt64(c)}');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('and32');
  and32(0, 0);
  and32(3, 1);
  and32(2, 3);
  and32(-2, 7);
  and32(-809434545, 901070595);
  print('and64');
  and64(0, 0);
  and64(3, 1);
  and64(2, 3);
  and64(-2, 7);
  and64(
    temper.int64(69248930, 331905133),
    temper.int64(-816115605, 1806109486),
  );
  print('or32');
  or32(0, 0);
  or32(0, 1);
  or32(2, 1);
  or32(2, 2);
  or32(3, 1);
  or32(2, 3);
  or32(-2, 7);
  or32(-809434545, 901070595);
  print('or64');
  or64(0, 0);
  or64(0, 1);
  or64(2, 1);
  or64(2, 2);
  or64(3, 1);
  or64(2, 3);
  or64(-2, 7);
  or64(temper.int64(69248930, 331905133), temper.int64(-816115605, 1806109486));
  print('bComp32');
  bComp32(0);
  bComp32(1);
  bComp32(-1);
  bComp32(2);
  bComp32(-2);
  bComp32(-809434545);
  bComp32(901070595);
  print('bComp64');
  bComp64(0);
  bComp64(1);
  bComp64(-1);
  bComp64(2);
  bComp64(-2);
  bComp64(temper.int64(69248930, 331905133));
  bComp64(temper.int64(-816115605, 1806109486));
  print('shl32');
  shl32(5, 0);
  shl32(5, 1);
  shl32(5, 2);
  shl32(5, 3);
  shl32(5, 4);
  shl32(5, 5);
  shl32(5, 20);
  shl32(5, 28);
  shl32(5, 29);
  shl32(5, 30);
  shl32(5, 31);
  shl32(5, 32);
  shl32(5, 33);
  shl32(5, -1);
  shl32(5, -30);
  shl32(-1, 0);
  shl32(-1, 1);
  shl32(-1, 2);
  print('shl64');
  shl64(5, 0);
  shl64(5, 1);
  shl64(5, 2);
  shl64(5, 3);
  shl64(5, 4);
  shl64(5, 5);
  shl64(5, 33);
  shl64(5, 62);
  shl64(5, 63);
  shl64(5, 64);
  shl64(5, -1);
  shl64(5, -60);
  shl64(-1, 0);
  shl64(-1, 1);
  shl64(-1, 2);
  print('shr32');
  shr32(128, 0);
  shr32(128, 1);
  shr32(128, 2);
  shr32(128, 3);
  shr32(128, 4);
  shr32(128, 5);
  shr32(128, 6);
  shr32(128, 7);
  shr32(128, 8);
  shr32(128, 9);
  shr32(128, 31);
  shr32(128, 32);
  shr32(128, 33);
  shr32(128, -1);
  shr32(128, -30);
  shr32(-128, 0);
  shr32(-128, 1);
  shr32(-128, 2);
  shr32(-128, 3);
  shr32(-128, 4);
  print('shr64');
  shr64(128, 0);
  shr64(128, 1);
  shr64(128, 2);
  shr64(128, 3);
  shr64(128, 4);
  shr64(128, 5);
  shr64(128, 6);
  shr64(128, 7);
  shr64(128, 8);
  shr64(128, 9);
  shr64(128, 32);
  shr64(128, 63);
  shr64(128, 64);
  shr64(128, 65);
  shr64(128, -1);
  shr64(128, -62);
  shr64(-128, 0);
  shr64(-128, 1);
  shr64(-128, 2);
  shr64(-128, 3);
  shr64(-128, 4);
  print('uShr32');
  uShr32(128, 0);
  uShr32(128, 1);
  uShr32(128, 2);
  uShr32(128, 3);
  uShr32(128, 4);
  uShr32(128, 5);
  uShr32(128, 6);
  uShr32(128, 7);
  uShr32(128, 8);
  uShr32(128, 9);
  uShr32(128, 31);
  uShr32(128, 32);
  uShr32(128, 33);
  uShr32(128, -1);
  uShr32(128, -30);
  uShr32(-128, 0);
  uShr32(-128, 1);
  uShr32(-128, 2);
  uShr32(-128, 3);
  uShr32(-128, 4);
  print('uShr64');
  uShr64(128, 0);
  uShr64(128, 1);
  uShr64(128, 2);
  uShr64(128, 3);
  uShr64(128, 4);
  uShr64(128, 5);
  uShr64(128, 6);
  uShr64(128, 7);
  uShr64(128, 8);
  uShr64(128, 9);
  uShr64(128, 32);
  uShr64(128, 63);
  uShr64(128, 64);
  uShr64(128, 65);
  uShr64(128, -1);
  uShr64(128, -62);
  uShr64(-128, 0);
  uShr64(-128, 1);
  uShr64(-128, 2);
  uShr64(-128, 3);
  uShr64(-128, 4);
}
