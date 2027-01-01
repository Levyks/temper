// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

Future<int> later(int n) {
  $init();
  final pb = temper.PromiseBuilder<int>();
  temper.launch(() async {
    pb.complete(temper.int32Mul(n, 2));
  });
  return pb.promise;
}

typedef Tick = void Function(int i);

temper.Generator<T> generated<T>(temper.Generator<T> Function() make) => make();

temper.Generator<temper.Empty> ticks(int n, Tick each) {
  $init();
  return generated<temper.Empty>(
    () => temper.Generator<temper.Empty>(() sync* {
      var i = 0;
      while (i < n) {
        each(i);
        yield temper.empty;
        i = (i + 1).toSigned(32);
      }
    }),
  );
}

List<int> passing(List<int> items, bool Function(int item) test) {
  $init();
  return temper.listFilter(items, test);
}

List<int> keptOr(List<int> items, bool Function(int item)? test) {
  $init();
  if (test != null) {
    return temper.listFilter(items, test);
  } else {
    return items;
  }
}

List<int> orderedBy(List<int> items, int Function(int left, int right) order) {
  $init();
  return temper.listSorted(items, order);
}

List<TOut> mappedAll<TIn, TOut>(List<TIn> items, TOut Function(TIn item) f) {
  $init();
  return temper.listMap(items, f);
}

bool Function(int item) above(int n) {
  $init();
  return (int i) => i > n;
}

sealed class HalveException extends temper.TemperException {}

final class Odd extends HalveException {
  final int n;

  Odd(this.n);

  @override
  String get message => 'odd (n: $n)';
}

typedef Risky = int Function(int n);

int guarded(Risky f, int n) {
  $init();
  try {
    return f(n);
  } on Odd {
    return -1;
  }
}

typedef Wide = int Function(int a1, int a2, int a3, int a4, int a5, int a6, int a7, int a8, int a9, int a10, int a11, int a12, int a13, int a14, int a15, int a16, int a17);
final Wide wideSum = (int a1, int a2, int a3, int a4, int a5, int a6, int a7, int a8, int a9, int a10, int a11, int a12, int a13, int a14, int a15, int a16, int a17) => ((((((((((((((((a1 +
                                                                a2).toSigned(32) +
                                                            a3).toSigned(32) +
                                                        a4).toSigned(32) +
                                                    a5).toSigned(32) +
                                                a6).toSigned(32) +
                                            a7).toSigned(32) +
                                        a8).toSigned(32) +
                                    a9).toSigned(32) +
                                a10).toSigned(32) +
                            a11).toSigned(32) +
                        a12).toSigned(32) +
                    a13).toSigned(32) +
                a14).toSigned(32) +
            a15).toSigned(32) +
        a16).toSigned(32) +
    a17).toSigned(32);

int wideApplied(Wide f) {
  $init();
  return f(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17);
}

void eachOf(List<int> items, void Function(int item) f) {
  $init();
  final int length = items.length;
  var i = 0;
  while (i < length) {
    final int item = temper.listGet(items, i);
    i = (i + 1).toSigned(32);
    f(item);
  }
}

final class Scaled {
  final int factor;
  final int Function(int item) adjust;

  const Scaled(this.factor, this.adjust);

  int applied(int Function(int item) f) {
    final int Function(int item) a = adjust;
    return a(f(factor));
  }
}

typedef Filtering = List<int> Function(List<int> items, bool Function(int item) test);

List<int> filteredBy(Filtering f, bool Function(int item) test) =>
    f(const <int>[1, 2, 3], test);

late int _total;

int get total {
  $init();
  return _total;
}

set total(int value) {
  $init();
  _total = value;
}

temper.Generator<T> startedAt<T>(
  int start,
  temper.Generator<T> Function(int item) make,
) => make(start);

temper.Generator<int> fibonacci() {
  $init();
  return generated<int>(
    () => temper.Generator<int>(() sync* {
      var a = 0;
      var b = 1;
      while (true) {
        yield a;
        final int next = (a + b).toSigned(32);
        a = b;
        b = next;
      }
    }),
  );
}

temper.Generator<int> collatz(int start) {
  $init();
  return startedAt<int>(
    start,
    (int first) => temper.Generator<int>(() sync* {
      int n = first;
      while (true) {
        yield n;
        if (n == 1) {
          break;
        }
        if (n.remainder(2) == 0) {
          n = (n ~/ 2).toSigned(32);
        } else {
          n = (temper.int32Mul(3, n) + 1).toSigned(32);
        }
      }
    }),
  );
}

List<int> take(temper.Generator<int> g, int n) {
  final taken = <int>[];
  while (taken.length < n) {
    final temper.GeneratorResult<int> r = g.next();
    if (r is temper.ValueResult<int>) {
      taken.add(r.value);
    } else {
      break;
    }
  }
  return List<int>.unmodifiable(taken);
}

String shown(List<int> ints) => temper.listJoin(ints, ' ', (int i) => '$i');

final class Counter {
  int n;

  Counter() : n = 0;

  void bump(String tag, int times) {
    print('$tag start');
    var i = 0;
    while (i < times) {
      final int before = n;
      n = (before + 1).toSigned(32);
      i = (i + 1).toSigned(32);
    }
    print('$tag done n=$n');
  }
}

late final Counter _c;

Counter get c {
  $init();
  return _c;
}

late final temper.PromiseBuilder<int> _gateA;

temper.PromiseBuilder<int> get gateA {
  $init();
  return _gateA;
}

late final temper.PromiseBuilder<int> _gateB;

temper.PromiseBuilder<int> get gateB {
  $init();
  return _gateB;
}

/// Throws a [Odd].
int halve(int n) {
  $init();
  if (n.remainder(2) != 0) {
    throw Odd(n);
  }
  return (n ~/ 2).toSigned(32);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final temper.Generator<temper.Empty> t =
      ticks(2, (int i) => print('tick $i'));
  t.next();
  t.next();
  t.next();
  final List<int> passed = passing(const <int>[1, 2, 3], (int i) => i != 2);
  print('passing ${passed.length}');
  final Risky risky = (int n) {
    if (n > 0) {
      return temper.int32Mul(n, 2);
    } else {
      throw Odd(n);
    }
  };
  final List<int> down =
      orderedBy(const <int>[2, 3, 1], (int a, int b) => (b - a).toSigned(32));
  final List<String> tagged =
      mappedAll<int, String>(const <int>[1, 2], (int i) => '#$i');
  print(
    'shapes ${keptOr(const <int>[1, 2, 3], null).length} ${keptOr(const <int>[1, 2, 3], above(1)).length} ${temper.listGet(down, 0)} ${temper.listGet(tagged, 1)} ${guarded(risky, 0)} ${guarded(risky, 4)} ${wideApplied(wideSum)}',
  );
  final bool Function(int item) big = above(1);
  _total = 0;
  eachOf(filteredBy(passing, big), (int i) {
    _total = (_total + i).toSigned(32);
  });
  final scaled = Scaled(3, (int n) => (n + 1).toSigned(32));
  print('plain ${scaled.applied((int n) => temper.int32Mul(n, 2))} $_total');
  print('fibonacci ${shown(take(fibonacci(), 10))}');
  print('collatz ${shown(take(collatz(6), 100))}');
  final temper.Generator<int> fib = fibonacci();
  take(fib, 5);
  print('then ${shown(take(fib, 3))}');
  _c = Counter();
  _gateA = temper.PromiseBuilder<int>();
  _gateB = temper.PromiseBuilder<int>();
  temper.launch(() async {
    _c.bump('A', 10000);
    int k;
    try {
      k = await temper.settled(_gateA.promise);
    } on temper.BrokenPromise {
      k = -1;
    }
    _c.bump('A$k', 10000);
  });
  temper.launch(() async {
    _c.bump('B', 10000);
    int k;
    try {
      k = await temper.settled(_gateB.promise);
    } on temper.BrokenPromise {
      k = -1;
    }
    _c.bump('B$k', 10000);
  });
  temper.launch(() async {
    print('opener: calling complete');
    _gateA.complete(1);
    _gateB.complete(2);
    print('opener: complete returned');
  });
}
