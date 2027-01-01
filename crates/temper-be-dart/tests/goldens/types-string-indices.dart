// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int indexOfChar(String s, int c) {
  var i = 0;
  while (temper.stringHasIndex(s, i)) {
    if (temper.stringGet(s, i) == c) {
      return i;
    }
    i = temper.stringNext(s, i);
  }
  return -1;
}

void comparePositions(String s, int a, int b) {
  final int delta = indexOfChar(s, a).compareTo(indexOfChar(s, b));
  final String relPos = delta < 0 ? 'before' : delta == 0 ? 'at' : 'after';
  String t1;
  try {
    t1 = temper.stringFromCodePoint(a);
  } on temper.InvalidCodePoint {
    t1 = '?';
  }
  String t2;
  try {
    t2 = temper.stringFromCodePoint(b);
  } on temper.InvalidCodePoint {
    t2 = '?';
  }
  print('\'$t1\' is $relPos \'$t2\' in "$s".');
}

bool has0(String s, int c) => indexOfChar(s, c) >= 0;

bool has1(String s, int c) {
  final int i = indexOfChar(s, c);
  return i >= 0;
}

bool has2(String s, int c) {
  final int i = indexOfChar(s, c);
  return i >= 0;
}

bool has3(String s, int c) {
  final int i = indexOfChar(s, c);
  return i >= 0;
}

bool has4(String s, int c) {
  final int i = indexOfChar(s, c);
  return i >= 0;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  comparePositions('cookie', 99, 105);
  comparePositions('cookie', 107, 111);
  comparePositions('cookie', 107, 107);
  comparePositions('cookie', 120, 99);
  comparePositions('cookie', 101, 120);
  comparePositions('cookie', 120, 121);
  final s = 'cookie';
  final List<int> list = const <int>[111, 105, 122];
  final int length = list.length;
  var i = 0;
  while (i < length) {
    final int c = temper.listGet(list, i);
    i = (i + 1).toSigned(32);
    String t3;
    try {
      t3 = temper.stringFromCodePoint(c);
    } on temper.InvalidCodePoint {
      t3 = '?';
    }
    print(
      '\'$t3\' in "$s": ${has0(s, c) ? 'y' : 'n'}, ${has1(s, c) ? 'y' : 'n'}, ${has2(s, c) ? 'y' : 'n'}, ${has3(s, c) ? 'y' : 'n'}, ${has4(s, c) ? 'y' : 'n'}',
    );
  }
  final stringBuilder = StringBuffer();
  stringBuilder.write('Hello');
  stringBuilder.write(',');
  final int afterComma = stringBuilder.length;
  stringBuilder.write(' World!');
  final String str = stringBuilder.toString();
  print(temper.stringSlice(str, 0, afterComma));
  print(temper.stringSlice(str, afterComma, str.length));
}
