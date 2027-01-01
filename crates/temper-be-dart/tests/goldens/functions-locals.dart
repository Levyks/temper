// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

String show(List<int> x) {
  final s = <String>[];
  s.add('[');
  var c = '';
  var i = 0;
  while (i < x.length) {
    s.add(c);
    s.add('${temper.listGet(x, i)}');
    c = ', ';
    i = (i + 1).toSigned(32);
  }
  s.add(']');
  return temper.listJoin(s, '', (String v) => v);
}

T nestBlock<T>(T Function() b) => b();

typedef BlockBody = void Function();

void nestBlockVoid(BlockBody b) {
  b();
}

void constantCapture(List<int> x, int a) {
  final int b = temper.int32Mul(a, 1);
  final List<int> out = temper.listMap(x, (int n) => (n + b).toSigned(32));
  print('constantCapture = ${show(out)}');
}

void constantCaptureNested(List<int> x, int a) {
  final int b = temper.int32Mul(a, 1);
  final List<int> out = nestBlock<List<int>>(
    () => temper.listMap(x, (int n) => (n + b).toSigned(32)),
  );
  print('constantCaptureNested = ${show(out)}');
}

void mutableCapture(List<int> x) {
  var sum = 0;
  final List<int> out = temper.listMap(x, (int n) {
    sum = (sum + n).toSigned(32);
    return sum;
  });
  print('mutableCapture = ${show(out)}; sum=$sum');
}

void mutableCaptureNested(List<int> x) {
  var sum = 0;
  final List<int> out = nestBlock<List<int>>(
    () => temper.listMap(x, (int n) {
      sum = (sum + n).toSigned(32);
      return sum;
    }),
  );
  print('mutableCaptureNested = ${show(out)}; sum=$sum');
}

void thresh(List<int> values, int value) {
  $init();
  value = (value + 1).toSigned(32);
  final List<int> result = temper.listFilter(values, (int it) => it > value);
  print('thresh length = ${result.length}');
}

void thresh2(List<int> values, int value) {
  $init();
  int value2 = value;
  value2 = (value2 + 1).toSigned(32);
  final List<int> result = temper.listFilter(values, (int it) => it > value2);
  print('thresh2 length = ${result.length}');
}

void selfRecursion(List<int> x) {
  void mapper(int i, List<int> out) {
    if (i < x.length) {
      out.add(temper.int32Mul(temper.listGet(x, i), 2));
      mapper((i + 1).toSigned(32), out);
    }
  }
  final out2 = <int>[];
  mapper(0, out2);
  print('selfRecursion = ${show(out2)}');
}

void selfRecursionNested(List<int> x) {
  void mapper(int i, List<int> out) {
    nestBlockVoid(() {
      if (i < x.length) {
        out.add(temper.int32Mul(temper.listGet(x, i), 2));
        mapper((i + 1).toSigned(32), out);
      }
    });
  }
  final out2 = <int>[];
  mapper(0, out2);
  print('selfRecursionNested = ${show(out2)}');
}

void mutualRecursion(List<int> x) {
  late final void Function(int, List<int>) walker;
  late final void Function(int, List<int>) putter;
  walker = (int i, List<int> out) {
    if (i < x.length) {
      putter(i, out);
    }
  };
  putter = (int i2, List<int> out2) {
    out2.add(temper.int32Mul(temper.listGet(x, i2), 2));
    walker((i2 + 1).toSigned(32), out2);
  };
  final out3 = <int>[];
  walker(0, out3);
  print('mutualRecursion = ${show(out3)}');
}

typedef Handler<T> = void Function(T item);

final class Hub<T> {
  final List<Handler<T>> _handlers;

  Hub() : _handlers = <Handler<T>>[];

  void onAction(Handler<T> handler) {
    _handlers.add(handler);
  }

  void actionPerformed(T item) {
    var i = 0;
    while (i < _handlers.length) {
      temper.listGet(_handlers, i)(item);
      i = (i + 1).toSigned(32);
    }
  }
}

List<int> gatherHandlers(Hub<int> hub) {
  final items = <int>[];
  var i = 0;
  while (i < 3) {
    final int i2 = i;
    hub.onAction((int item) => items.add((item + i2).toSigned(32)));
    i = (i + 1).toSigned(32);
  }
  return items;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  constantCapture(const <int>[1, 2, 3], 1);
  constantCaptureNested(const <int>[1, 2, 3], 1);
  mutableCapture(const <int>[1, 2, 3]);
  mutableCaptureNested(const <int>[1, 2, 3]);
  thresh(const <int>[4, 5, 6], 4);
  thresh2(const <int>[4, 5, 6], 4);
  selfRecursion(const <int>[1, 2, 3]);
  selfRecursionNested(const <int>[1, 2, 3]);
  mutualRecursion(const <int>[1, 2, 3]);
  final hub = Hub<int>();
  final List<int> items = gatherHandlers(hub);
  hub.actionPerformed(1);
}
