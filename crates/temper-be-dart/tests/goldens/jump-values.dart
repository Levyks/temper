// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

late int _steps;

int get steps {
  $init();
  return _steps;
}

set steps(int value) {
  $init();
  _steps = value;
}

int step(int n) {
  steps = (steps + 1).toSigned(32);
  print('step $n');
  return n;
}

int pair(int a, int b) => (temper.int32Mul(a, 10) + b).toSigned(32);

/// Throws a [temper.ParseException].
int parse(String s) => temper.stringToInt32(s);

int? next(int? y) {
  int x;
  if (y == null) {
    return null;
  } else {
    x = y;
  }
  return (x + 1).toSigned(32);
}

int sumPresent(List<int?> ys) {
  var sum = 0;
  var i = 0;
  while (i < ys.length) {
    int t1;
    final int? subject1 = temper.listGet(ys, i);
    if (subject1 == null) {
      i = (i + 1).toSigned(32);
      continue;
    } else {
      t1 = subject1;
    }
    sum = (sum + t1).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  return sum;
}

int sumUntilBad(List<String> words) {
  var sum = 0;
  var i = 0;
  while (i < words.length) {
    int t3;
    int? held1 = null;
    try {
      held1 = parse(temper.listGet(words, i));
    } on temper.ParseException {
    }
    if (held1 == null) {
      break;
    } else {
      t3 = held1;
    }
    sum = (sum + t3).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  return sum;
}

int parsedOr(String s) {
  int t;
  int? held = null;
  try {
    held = parse(s);
  } on temper.ParseException {
  }
  if (held == null) {
    return -1;
  } else {
    t = held;
  }
  return t;
}

int? after(int i) {
  if (i < 3) {
    return (i + 1).toSigned(32);
  } else {
    return null;
  }
}

String stepped() {
  var seen = '';
  var i = 0;
  while (i < 6) {
    if (i == 1) {
      final int? subject = after(i);
      i = subject == null ? 9 : subject;
      continue;
    }
    seen = '$seen$i';
    final int? subject2 = after(i);
    i = subject2 == null ? 9 : subject2;
  }
  return seen;
}

int paired(int? y) {
  final int int321 = step(1);
  int t4;
  if (y == null) {
    return -2;
  } else {
    t4 = y;
  }
  return pair(int321, t4);
}

List<int> listed(int? y, int? z) {
  int t5;
  if (y == null) {
    return const <int>[];
  } else {
    t5 = y;
  }
  int t2;
  if (z == null) {
    return const <int>[9];
  } else {
    t2 = z;
  }
  return temper.listOf(<int>[1, t5, 3, t2]);
}

String shown(int? y) {
  int t6;
  if (y == null) {
    return 'none';
  } else {
    t6 = y;
  }
  return 'y=$t6';
}

String both(bool t, int? y) {
  bool ok;
  if (t && y != null) {
    ok = true;
  } else {
    return 'no';
  }
  return 'ok $ok';
}

String sign(int n) {
  int t7;
  if (n > 0) {
    t7 = 1;
  } else if (n < 0) {
    t7 = -1;
  } else {
    return 'zero';
  }
  return '${pair(0, t7)}';
}

void firstWord(String? text) {
  String t;
  if (text == null) {
    return;
  } else {
    t = text;
  }
  print('first ${temper.listGet(temper.stringSplit(t, ' '), 0)}');
}

int early() => 7;

int partly() {
  step(2);
  return step(3);
}

String doJumps(List<int?> ys) {
  var seen = '';
  var i = 0;
  while (i < ys.length) {
    int v;
    final int? subject = temper.listGet(ys, i);
    if (subject == null) {
      seen = '${seen}a';
      if (i == 1) {
        i = (i + 1).toSigned(32);
        continue;
      }
      seen = '${seen}b';
      break;
    } else {
      v = subject;
    }
    seen = '$seen$v';
    i = (i + 1).toSigned(32);
  }
  return seen;
}

String doReturn(int? y, int z) {
  int v;
  int int32;
  if (y == null) {
    if (z > 0) {
      if (z > 5) {
        return 'big';
      }
      return 'pos';
    }
    int32 = 0;
  } else {
    int32 = y;
  }
  v = int32;
  return 'v$v';
}

int trio(int a, int b, int c) => ((a + b).toSigned(32) + c).toSigned(32);

int ordered(List<int?> ys) {
  var sum = 0;
  var i = 0;
  while (i < ys.length) {
    final int int322 = step((10 + i).toSigned(32));
    int t8;
    final int? subject3 = temper.listGet(ys, i);
    if (subject3 == null) {
      step((20 + i).toSigned(32));
      i = (i + 1).toSigned(32);
      continue;
    } else {
      t8 = subject3;
    }
    sum = (sum + trio(int322, t8, step((30 + i).toSigned(32)))).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  return sum;
}

String nested(List<int?> xs, List<int?> ys) {
  var seen = '';
  var i = 0;
  while (i < xs.length) {
    int v;
    final int? subject = temper.listGet(xs, i);
    if (subject == null) {
      final int? subject2 = temper.listGet(ys, i);
      if (subject2 == null) {
        break;
      } else {
        v = subject2;
      }
    } else {
      v = subject;
    }
    seen = '$seen$v';
    i = (i + 1).toSigned(32);
  }
  return seen;
}

String gridded(List<List<int?>> rows) {
  var seen = '';
  var i = 0;
  outer:
  while (i < rows.length) {
    final List<int?> row = temper.listGet(rows, i);
    var j = 0;
    while (j < row.length) {
      int v;
      final int? subject = temper.listGet(row, j);
      if (subject == null) {
        break outer;
      } else {
        v = subject;
      }
      int w;
      final int? subject2 = v < 0 ? null : v;
      if (subject2 == null) {
        seen = '$seen-';
        i = (i + 1).toSigned(32);
        continue outer;
      } else {
        w = subject2;
      }
      seen = '$seen$w';
      j = (j + 1).toSigned(32);
    }
    seen = '$seen|';
    i = (i + 1).toSigned(32);
  }
  return seen;
}

String firstBig(List<List<int?>> rows, List<int?> keys) {
  var seen = '';
  var i = 0;
  outer:
  while (i < rows.length) {
    int k;
    final int? subject = temper.listGet(keys, i);
    int int32;
    if (subject == null) {
      final List<int?> row = temper.listGet(rows, i);
      var first = -1;
      var j = 0;
      while (j < row.length) {
        int v;
        final int? subject2 = temper.listGet(row, j);
        if (subject2 == null) {
          i = (i + 1).toSigned(32);
          continue outer;
        } else {
          v = subject2;
        }
        if (v > 5) {
          break outer;
        }
        if (v > 2) {
          first = v;
          break;
        }
        j = (j + 1).toSigned(32);
      }
      int32 = first;
    } else {
      int32 = subject;
    }
    k = int32;
    seen = '$seen$k,';
    i = (i + 1).toSigned(32);
  }
  return seen;
}

String viaOrelse(List<String> words) {
  var seen = '';
  var i = 0;
  while (i < words.length) {
    int n;
    int? held = null;
    try {
      held = parse(temper.listGet(words, i));
    } on temper.ParseException {
    }
    if (held == null) {
      seen = '$seen!';
      if (i > 2) {
        break;
      }
      i = (i + 1).toSigned(32);
      continue;
    } else {
      n = held;
    }
    seen = '$seen$n';
    i = (i + 1).toSigned(32);
  }
  return seen;
}

String viaIf(int n) {
  String s;
  String string;
  if (n > 0) {
    string = 'pos';
  } else {
    if (n < -5) {
      return 'low';
    }
    string = 'neg';
  }
  s = string;
  return 's=$s';
}

String escaped(String text) {
  final out = StringBuffer();
  var i = 0;
  while (temper.stringHasIndex(text, i)) {
    String esc;
    final int subject = temper.stringGet(text, i);
    if (subject == 60) {
      esc = '&lt;';
    } else if (subject == 62) {
      esc = '&gt;';
    } else {
      temper.appendBetween(out, text, i, temper.stringNext(text, i));
      i = temper.stringNext(text, i);
      continue;
    }
    out.write(esc);
    i = temper.stringNext(text, i);
  }
  return out.toString();
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _steps = 0;
  final int? part = next(1);
  final string1 = '${part == null ? 'null' : '$part'} ';
  final int? part2 = next(null);
  print('$string1${part2 == null ? 'null' : '$part2'}');
  print(
    '${sumPresent(const <int?>[1, null, 3])} ${sumUntilBad(const <String>['1', '2', 'x', '4'])}',
  );
  print('${parsedOr('12')} ${parsedOr('x')} ${stepped()}');
  print('${paired(3)} ${paired(null)}');
  print(
    '${listed(2, 4).length} ${listed(null, 4).length} ${temper.listGet(listed(2, null), 0)}',
  );
  print('${shown(5)} ${shown(null)}');
  print('${both(true, 1)} ${both(true, null)} ${both(false, 1)}');
  print('${sign(4)} ${sign(-4)} ${sign(0)}');
  firstWord('hello there');
  firstWord(null);
  print(
    '${doJumps(const <int?>[1, null, 2, null, 3])} ${doReturn(1, 0)} ${doReturn(null, 9)} ${doReturn(null, 1)} ${doReturn(null, 0)}',
  );
  print('${ordered(const <int?>[1, null])}');
  print(
    '${nested(const <int?>[1, null, null, 4], const <int?>[0, 7, null, 0])} ${viaOrelse(const <String>['1', 'x', '2', 'y', 'z', '3'])}',
  );
  print(
    '${gridded(const <List<int?>>[<int?>[1, 2], <int?>[3, -1, 4], <int?>[5, null, 6], <int?>[7]])} ${firstBig(const <List<int?>>[<int?>[1, 3], <int?>[null, 1], <int?>[4], <int?>[9], <int?>[1]], const <int?>[7, null, null, null, null])}',
  );
  print('${viaIf(1)} ${viaIf(-1)} ${viaIf(-9)}');
  print('${early()} ${partly()} $_steps');
  print(escaped('a<b>c'));
}
