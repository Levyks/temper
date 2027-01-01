// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final n = 200000;
  final source = <int>[];
  var i = 0;
  while (i < n) {
    source.add(i);
    i = (i + 1).toSigned(32);
  }
  final List<int> values = List<int>.unmodifiable(source);
  final b = <int>[];
  temper.listAddAll(b, values);
  temper.listAddAll(b, values, 0);
  temper.listAddAt(b, -1, n);
  temper.listAddAll(b, values, n);
  print(
    '${b.length} ${temper.listGet(b, 0)} ${temper.listGet(b, (n - 1).toSigned(32))} ${temper.listGet(b, n)} ${temper.listGet(b, temper.int32Mul(2, n))} ${temper.listGet(b, (temper.int32Mul(2, n) + 1).toSigned(32))} ${temper.listGet(b, temper.int32Mul(3, n))}',
  );
  final twice = <int>[];
  temper.listAddAll(twice, values);
  temper.listAddAll(twice, twice, 1);
  print(
    '${twice.length} ${temper.listGet(twice, 0)} ${temper.listGet(twice, 1)} ${temper.listGet(twice, n)} ${temper.listGet(twice, (n + 1).toSigned(32))}',
  );
  final s = <int>[];
  s.add(7);
  s.add(8);
  final List<int> removed = temper.listSplice(s, 1, 0, values);
  print(
    '${s.length} ${removed.length} ${temper.listGet(s, 0)} ${temper.listGet(s, 1)} ${temper.listGet(s, n)} ${temper.listGet(s, (n + 1).toSigned(32))}',
  );
  final c = <int>[];
  c.add(7);
  c.add(8);
  temper.listSplice(c, -1, 0, values);
  temper.listSplice(c, temper.int32Mul(10, n), 0, values);
  print(
    '${c.length} ${temper.listGet(c, 0)} ${temper.listGet(c, (n - 1).toSigned(32))} ${temper.listGet(c, n)} ${temper.listGet(c, (n + 1).toSigned(32))} ${temper.listGet(c, (n + 2).toSigned(32))} ${temper.listGet(c, (temper.int32Mul(2, n) + 1).toSigned(32))}',
  );
  final own = <int>[];
  temper.listAddAll(own, values);
  final List<int> gone = temper.listSplice(own, 0, 1, own);
  print(
    '${own.length} ${gone.length} ${temper.listGet(own, 0)} ${temper.listGet(own, (n - 1).toSigned(32))} ${temper.listGet(own, n)} ${temper.listGet(own, (temper.int32Mul(2, n) - 2).toSigned(32))}',
  );
  final List<int> kept = temper.listFilter(values, (int x) => x != 5);
  print(
    '${kept.length} ${temper.listGet(kept, 4)} ${temper.listGet(kept, 5)} ${temper.listGet(kept, (n - 2).toSigned(32))}',
  );
  final codes = <int>[];
  var i2 = 0;
  while (i2 < n) {
    codes.add((97 + i2.remainder(3)).toSigned(32));
    i2 = (i2 + 1).toSigned(32);
  }
  String text;
  try {
    text = temper.stringFromCodePoints(List<int>.unmodifiable(codes));
  } on temper.InvalidCodePoint {
    text = '';
  }
  final int four = temper.stringNext(
    text,
    temper.stringNext(
      text,
      temper.stringNext(text, temper.stringNext(text, 0)),
    ),
  );
  print(
    '${temper.stringCountBetween(text, 0, text.length)} ${temper.stringSlice(text, 0, four)}',
  );
}
