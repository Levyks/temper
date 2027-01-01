// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

typedef Counter = int Function();
typedef IntOp = int Function(int x);

Counter makeCounter(int start) {
  int count = start;
  return () {
    count = (count + 1).toSigned(32);
    return count;
  };
}

IntOp twice(IntOp f) => (int x) => f(f(x));

int applyTo(IntOp f, int x) => f(x);

int addOne(int x) => (x + 1).toSigned(32);

final class Scaler {
  static int triple(int x) => temper.int32Mul(x, 3);
}

final class Button {
  final String label;
  final Counter onPress;

  const Button(this.label, this.onPress);

  String press() => '$label ${onPress()}';
}

final List<int> ns = const <int>[5, 2, 8, 1, 4];

void drive(int steps, temper.Generator<temper.Empty> Function() body) {
  final temper.Generator<temper.Empty> g = body();
  var s = 0;
  while (s < steps) {
    g.next();
    s = (s + 1).toSigned(32);
  }
}

int sumFrom(List<int> xs, int least) {
  var sum = 0;
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final int x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    if (x < least) {
      continue;
    }
    sum = (sum + x).toSigned(32);
  }
  return sum;
}

int doubles(String s) {
  var n = 0;
  final int end = s.length;
  var i = 0;
  int prev = i;
  while (i.compareTo(end) < 0) {
    if (prev.compareTo(i) < 0 &&
        temper.stringGet(s, prev) == temper.stringGet(s, i)) {
      n = (n + 1).toSigned(32);
    }
    prev = i;
    i = temper.stringNext(s, i);
  }
  return n;
}

int climb(int x) {
  int d;
  if (x == 0) {
    int down(int n) {
      if (n <= x) {
        return 0;
      } else {
        return (down((n - 1).toSigned(32)) + 1).toSigned(32);
      }
    }
    d = down(3);
  } else {
    return -1;
  }
  d = (d + 1).toSigned(32);
  if (d == 4) {
    final int top = (d + 1).toSigned(32);
    int up(int n) {
      if (n >= top) {
        return n;
      } else {
        return up((n + 1).toSigned(32));
      }
    }
    return up(d);
  } else {
    return d;
  }
}

final class Gate {
  IntOp? check;

  Gate() : check = null;

  bool allows(int n) {
    final IntOp? c = check;
    if (c == null) {
      return true;
    } else {
      return c(n) > 0;
    }
  }

  int passed(int n) {
    final IntOp? c = check;
    if (c != null) {
      return c(n);
    } else {
      return n;
    }
  }
}

bool stringIsPalindrome(String s) {
  var i = 0;
  int j = s.length;
  while (i.compareTo(j) < 0) {
    j = temper.stringPrev(s, j);
    if (temper.stringGet(s, i) != temper.stringGet(s, j)) {
      return false;
    }
    i = temper.stringNext(s, i);
  }
  return true;
}

int intOrZero(int? n) {
  if (n == null) {
    return 0;
  } else {
    return n;
  }
}

T listFirstOr<T>(List<T> ls, T d) {
  if (ls.isEmpty) {
    return d;
  } else {
    return temper.listGet(ls, 0);
  }
}

String stringPadded(String s, int n, [String? fill]) {
  fill ??= '.';
  String out = s;
  var i = 0;
  while (i < n) {
    out = '$out$fill';
    i = (i + 1).toSigned(32);
  }
  return out;
}

String gatePassed(Gate g, String s) => '$s ${g.allows(1)}';

late final Map<String, int> _named;

Map<String, int> get named {
  $init();
  return _named;
}

O listFirstThrough<T, O>(List<T> ls, O Function(T item) f) =>
    f(temper.listGet(ls, 0));

typedef Step = int Function(int n);
typedef Mapping<A, B> = B Function(A a);

List<int> kept(List<int> xs, bool Function(int item) keep) =>
    temper.listFilter(xs, keep);

List<int> ordered(List<int> xs, int Function(int left, int right) order) =>
    temper.listSorted(xs, order);

int summed(List<int> xs, int Function(int accumulated, int item) add) =>
    temper.listReduceFrom(xs, 0, add);

List<String> shown(
  Map<String, int> m,
  String Function(String key, int value) show,
) => temper.mapToListWith(m, show);

void visited(Map<String, int> m, void Function(String key, int value) see) {
  temper.mapForEach(m, see);
}

typedef IntOrder = int Function(int a, int b);

int backwards(int a, int b) => (b - a).toSigned(32);

typedef MaybeInt = int? Function(int n);

int orZero(int? n) {
  if (n == null) {
    return 0;
  } else {
    return n;
  }
}

late String _seen;

String get seen {
  $init();
  return _seen;
}

set seen(String value) {
  $init();
  _seen = value;
}

int orLess(MaybeInt m, int n) {
  final int? subject = m(n);
  if (subject == null) {
    return -1;
  } else {
    return subject;
  }
}

List<double> scaleAll(List<double> xs, double Function(double item) f) =>
    temper.listMap(xs, f);

List<int> sizeAll(List<String> xs, int Function(String item) f) =>
    temper.listMap(xs, f);

List<String> nameAll(List<int> xs, String Function(int item) f) =>
    temper.listMap(xs, f);

List<double> halveAll(List<int> xs, double Function(int item) f) =>
    temper.listMap(xs, f);

T mapTwice<T>(T Function(T item) f, T x) => f(f(x));

double Function(double item) scaler(double k) => (double x) => x * k;

int bumpWith(int n, [int Function(int item)? f]) {
  f ??= addOne;
  return f(n);
}

bool Function(double item) orNever(bool Function(double item)? maybe) {
  if (maybe == null) {
    return (double x) => false;
  } else {
    return maybe;
  }
}

void primitiveRoles() {
  final int Function(int item) incr = addOne;
  final double Function(double item) doubleIt = scaler(2.0);
  int wide(int n) => n * 3;
  bool tiny(double x) => x.compareTo(1.0) < 0;
  int three() => 3;
  double half() => 0.5;
  bool yes() => true;
  var tally = 0;
  void count(int n2) {
    tally = (tally + n2).toSigned(32);
  }
  double times(double a, double x2) => a * x2;
  int keyed(String k, int v) => temper.int32Mul(v, 10);
  var notes = '';
  void note(String k2, int v2) {
    notes = '$notes$k2$v2';
  }
  final List<double> floats = const <double>[0.5, 1.5, 2.0];
  final int length = ns.length;
  var i = 0;
  while (i < length) {
    final int item = temper.listGet(ns, i);
    i = (i + 1).toSigned(32);
    count(item);
  }
  temper.mapForEach(named, note);
  final List<double> scaled = scaleAll(floats, doubleIt);
  final List<int> sizes = sizeAll(const <String>['ab', 'c'], (String s) {
    if (s == 'c') {
      return 1;
    } else {
      return 2;
    }
  });
  final List<String> names = nameAll(const <int>[1, 2], (int n3) => 'n$n3');
  final List<double> halves =
      halveAll(const <int>[1, 3], (int n4) => n4.toDouble() * 0.5);
  print(
    'primitive ${temper.float64ToString(temper.listGet(scaled, 2))} ${temper.listGet(sizes, 0)} ${temper.listGet(names, 1)} ${temper.float64ToString(temper.listGet(halves, 1))} ${mapTwice(incr, 3)} ${temper.float64ToString(mapTwice(doubleIt, 1.5))} ${applyTo(incr, 1)} ${wide(2)}',
  );
  print(
    'primitive ${temper.listFilter(floats, tiny).length} ${three()} ${temper.float64ToString(half())} ${yes()} $tally ${temper.float64ToString(temper.listReduceFrom(floats, 1.0, times))} ${temper.listGet(temper.mapToListWith(named, keyed), 1)} $notes',
  );
  final List<double Function(double item)> scalers =
      temper.listOf(<double Function(double item)>[doubleIt, scaler(3.0)]);
  final bool Function(double item)? maybeTiny = tiny;
  final bool Function(double item) tinyAgain = orNever(maybeTiny);
  final List<double> kept = temper.listFilter(
    floats,
    maybeTiny == null ? ((double x3) => true) : maybeTiny,
  );
  print(
    'held ${temper.float64ToString(temper.listGet(scalers, 1)(2.0))} ${temper.float64ToString(temper.listGet(scaleAll(floats, temper.listGet(scalers, 0)), 1))} ${bumpWith(1)} ${bumpWith(2, incr)} ${tinyAgain(0.5)} ${temper.listFilter(floats, tinyAgain).length} ${orNever(null)(0.5)} ${kept.length}',
  );
  final List<bool Function(double item)> checks = temper.listOf(
    <bool Function(double item)>[
      maybeTiny == null ? ((double x4) => true) : maybeTiny,
      tiny,
    ],
  );
  final List<int Function(int item)> bumps = temper.listOf(
    <int Function(int item)>[(int x5) => (x5 + 1).toSigned(32)],
  );
  print(
    'listed ${temper.listGet(checks, 0)(0.5)} ${temper.listFilter(floats, temper.listGet(checks, 1)).length} ${temper.listGet(bumps, 0)(2)}',
  );
}

typedef Pred = bool Function(int x);
late int _consumed;

int get consumed {
  $init();
  return _consumed;
}

set consumed(int value) {
  $init();
  _consumed = value;
}

T applied<T>(T Function(T item) f, T x) => f(x);

bool tinyOrNot(bool Function(double item)? p) {
  if (p != null) {
    return p(0.5);
  } else {
    return false;
  }
}

final class Tally {
  final int n;

  const Tally(this.n);

  int get() => n;
}

late Tally _tallyNow;

Tally get tallyNow {
  $init();
  return _tallyNow;
}

set tallyNow(Tally value) {
  $init();
  _tallyNow = value;
}

void retally() {
  tallyNow = Tally(2);
}

late int _tallies;

int get tallies {
  $init();
  return _tallies;
}

set tallies(int value) {
  $init();
  _tallies = value;
}

Tally nextTally() {
  tallies = (tallies + 1).toSigned(32);
  return Tally(temper.int32Mul(tallies, 10));
}

String boundLocal() {
  var t = Tally(3);
  Counter g;
  final Tally receiver = t;
  g = () => receiver.get();
  t = Tally(4);
  return '${g()} ${t.get()}';
}

int factorialOf(int n) {
  if (n <= 1) {
    return 1;
  } else {
    return temper.int32Mul(n, factorialOf((n - 1).toSigned(32)));
  }
}

int halfOf(int x) {
  $init();
  return (x ~/ 2).toSigned(32);
}

int untypedLocal() {
  int thrice(int x) => temper.int32Mul(x, 3);
  int countDown(int n) {
    if (n <= 0) {
      return 0;
    } else {
      return (countDown((n - 1).toSigned(32)) + 2).toSigned(32);
    }
  }
  return ((thrice(2) + applyTo(thrice, 3)).toSigned(32) + countDown(2)).toSigned(32);
}

int solvedLocal() {
  final List<int> doubled =
      temper.listMap(const <int>[1, 2, 3], (int n) => temper.int32Mul(n, 2));
  return temper.listGet(doubled, 2);
}

final bool Function(int item) selfCalled =
    (int n) => n <= 0 || !selfCalled((n - 1).toSigned(32));
final bool Function(int item) oddAtTop =
    (int n) => n != 0 && evenAtTop((n - 1).toSigned(32));
final bool Function(int item) evenAtTop =
    (int n) => n == 0 || oddAtTop((n - 1).toSigned(32));

String selfReferring() {
  final step = 2;
  bool evenly(int n) => n == 0 || n > 0 && evenly((n - step).toSigned(32));
  String sizes(int n2) {
    if (n2 <= 0) {
      return '.';
    } else {
      return '$n2${sizes((n2 - 1).toSigned(32))}';
    }
  }
  int passed(int x) {
    if (x <= 1) {
      return x;
    } else {
      return applyTo(passed, (x - 2).toSigned(32));
    }
  }
  return '${evenly(6)} ${evenly(3)} ${sizes(3)} ${passed(7)}';
}

typedef IntCheck = bool Function(int n);

IntCheck checkOf(bool Function(int item)? maybe) =>
    maybe == null ? ((int n) => n > 5) : maybe;

T same<T>(T x) => x;

bool pickedHere(bool c) {
  final IntCheck held = c ? ((int n) => n < 0) : ((int n2) => n2 > 0);
  return held(-1);
}

final class Climber {
  final int limit;

  const Climber(this.limit);

  int scaled(int x) => temper.int32Mul(x, limit);

  String evens() {
    int descend(int n) {
      if (n <= limit) {
        return 0;
      } else {
        return (descend((n - 2).toSigned(32)) + 1).toSigned(32);
      }
    }
    return '${descend(10)} ${temper.listJoin(temper.listMap(const <int>[5, 7], descend), ',', (int n2) => '$n2')}';
  }

  int odds(int from) {
    int ascend(int n) {
      if (n >= limit) {
        return n;
      } else {
        return ascend((n + 2).toSigned(32));
      }
    }
    return ascend(from);
  }

  int ping(int k) {
    late final int Function(int) pinged;
    late final int Function(int) ponged;
    pinged = (int j) {
      if (j <= 0) {
        return limit;
      } else {
        return ponged((j - 1).toSigned(32));
      }
    };
    ponged = (int j2) => (pinged((j2 - 1).toSigned(32)) +
        temper.listGet<int>(
          temper.listMap(const <int>[1], (int x) => scaled(x)),
          0,
        )).toSigned(32);
    return pinged(k);
  }
}

late int _voided;

int get voided {
  $init();
  return _voided;
}

set voided(int value) {
  $init();
  _voided = value;
}

int bumpedBy(int n) {
  voided = (voided + n).toSigned(32);
  return n;
}

abstract mixin class Named {
  String get name;
}

final class Dog implements Named {
  @override
  final String name;

  const Dog(this.name);
}

typedef Flip<A, B> = A Function(B b);
typedef Tagged<T> = int Function(int x);
typedef Namer<T extends Named> = String Function(T x);

int flipped(Flip<int, String> f) => f('abc');

int tagged<T>(Tagged<T> t) => t(1);

String nameWith<T extends Named>(Namer<T> n, T x) => '${n(x)}/${x.name}';

final class TagBox {
  int run<T>(Tagged<T> t) => t(2);
}

void specialized() {
  final List<int> longs = const <int>[1, 2, 3];
  final List<double> halves = const <double>[0.5, 1.5];
  final List<int> counts = const <int>[3, 1, 2];
  final Map<String, double> byFloat = temper.mapOf<String, double>(
    temper.listOf(
      <MapEntry<String, double>>[
        MapEntry<String, double>('a', 1.5),
        MapEntry<String, double>('b', 2.5),
      ],
    ),
  );
  final Map<String, int> byLong = temper.mapOf<String, int>(
    temper.listOf(<MapEntry<String, int>>[MapEntry<String, int>('a', 1)]),
  );
  final Map<int, int> byInt = temper.mapOf<int, int>(
    temper.listOf(<MapEntry<int, int>>[MapEntry<int, int>(1, 2)]),
  );
  double addD(double a, double x) => a + x;
  int addI(int a2, int x2) => (a2 + x2).toSigned(32);
  int addL(int a3, int x3) => a3 + x3;
  int downL(int a4, int b) {
    if (a4 < b) {
      return 1;
    } else if (a4 > b) {
      return -1;
    } else {
      return 0;
    }
  }
  print(
    'accumulated ${temper.float64ToString(temper.listReduceFrom(halves, 1.0, addD))} ${temper.listReduceFrom(counts, 0, addI)} ${temper.listReduce(longs, addL)} ${temper.float64ToString(addD(1.0, 2.0))} ${addI(1, 2)} ${addL(1, 2)} ${temper.listGet(temper.listSorted(longs, downL), 0)} ${downL(1, 2)}',
  );
  var sunk = '';
  void sinkD(double x4) {
    sunk = '$sunk d${temper.float64ToString(x4)}';
  }
  void sinkI(int x5) {
    sunk = '$sunk i$x5';
  }
  void sinkL(int x6) {
    sunk = '$sunk l$x6';
  }
  void seeD(String k, double v) {
    sunk = '$sunk $k${temper.float64ToString(v)}';
  }
  void seeI(int k2, int v2) {
    sunk = '$sunk $k2:$v2';
  }
  void seeL(String k3, int v3) {
    sunk = '$sunk $k3$v3';
  }
  {
    final int length = halves.length;
    var i = 0;
    while (i < length) {
      final double item = temper.listGet(halves, i);
      i = (i + 1).toSigned(32);
      sinkD(item);
    }
  }
  {
    final int length = counts.length;
    var i = 0;
    while (i < length) {
      final int item = temper.listGet(counts, i);
      i = (i + 1).toSigned(32);
      sinkI(item);
    }
  }
  {
    final int length = longs.length;
    var i = 0;
    while (i < length) {
      final int item = temper.listGet(longs, i);
      i = (i + 1).toSigned(32);
      sinkL(item);
    }
  }
  temper.mapForEach(byFloat, seeD);
  temper.mapForEach(byInt, seeI);
  temper.mapForEach(byLong, seeL);
  sinkD(9.5);
  sinkI(9);
  sinkL(9);
  seeD('z', 0.5);
  seeI(7, 8);
  seeL('y', 4);
  print('consumed$sunk');
  double mixD(double k4, double v4) => k4 * v4;
  int mixI(int k5, int v5) => (k5 + v5).toSigned(32);
  int mixL(int k6, int v6) => k6 - v6;
  double toD(String k7, double v7) => v7 * 2.0;
  int toI(String k8, int v8) => 7;
  int toL(String k9, int v9) => v9 + 1;
  print(
    'entries ${temper.float64ToString(mixD(2.0, 1.5))} ${mixI(1, 2)} ${mixL(5, 2)} ${temper.listGet(temper.mapToListWith(byInt, mixI), 0)} ${temper.float64ToString(temper.listGet(temper.mapToListWith(byFloat, toD), 1))} ${temper.listGet(temper.mapToListWith(byLong, toI), 0)} ${temper.listGet(temper.mapToListWith(byLong, toL), 0)} ${temper.float64ToString(toD('k', 1.0))} ${toI('k', 1)} ${toL('k', 1)}',
  );
  double mDD(double x7) => x7 * 2.0;
  int mDI(double x8) {
    if (x8.compareTo(1.0) > 0) {
      return 1;
    } else {
      return 0;
    }
  }
  int mDL(double x9) => 2;
  double mID(int x10) => x10.toDouble() * 0.25;
  int mII(int x11) => temper.int32Mul(x11, 10);
  int mIL(int x12) => x12;
  double mLD(int x13) => 0.25;
  int mLI(int x14) => 4;
  int mLL(int x15) => x15 * 3;
  String mDO(double x16) => 'd${temper.float64ToString(x16)}';
  String mIO(int x17) => 'i$x17';
  String mLO(int x18) => 'l$x18';
  double mOD(String s) => 1.0;
  int mOI(String s2) => 5;
  int mOL(String s3) => 9;
  print(
    'mapped ${temper.float64ToString(temper.listGet(temper.listMap(halves, mDD), 1))} ${temper.listGet(temper.listMap(halves, mDI), 1)} ${temper.listGet(temper.listMap(halves, mDL), 0)} ${temper.float64ToString(temper.listGet(temper.listMap(counts, mID), 0))} ${temper.listGet(temper.listMap(counts, mII), 1)} ${temper.listGet(temper.listMap(counts, mIL), 2)} ${temper.float64ToString(temper.listGet(temper.listMap(longs, mLD), 0))} ${temper.listGet(temper.listMap(longs, mLI), 0)} ${temper.listGet(temper.listMap(longs, mLL), 2)}',
  );
  print(
    'mapped ${temper.listGet(temper.listMap(halves, mDO), 0)} ${temper.listGet(temper.listMap(counts, mIO), 0)} ${temper.listGet(temper.listMap(longs, mLO), 0)} ${temper.float64ToString(temper.listGet(temper.listMap(const <String>['s'], mOD), 0))} ${temper.listGet(temper.listMap(const <String>['s'], mOI), 0)} ${temper.listGet(temper.listMap(const <String>['s'], mOL), 0)}',
  );
  print(
    'mapped ${temper.float64ToString(mDD(1.0))} ${mDI(0.5)} ${mDL(0.5)} ${temper.float64ToString(mID(2))} ${mII(2)} ${mIL(2)} ${temper.float64ToString(mLD(1))} ${mLI(1)} ${mLL(2)} ${mDO(1.5)} ${mIO(2)} ${mLO(3)} ${temper.float64ToString(mOD('s'))} ${mOI('s')} ${mOL('s')}',
  );
  bool pD(double x19) => x19.compareTo(1.0) < 0;
  bool pI(int x20) => x20 > 1;
  bool pL(int n) => n > 1;
  bool sB() => true;
  double sD() => 0.5;
  int sI() => 3;
  int sL() => 7;
  final bool Function(int item)? maybeL = pL;
  final bool Function(int item)? noL = null;
  print(
    'tested ${temper.listFilter(halves, pD).length} ${temper.listFilter(counts, pI).length} ${temper.listFilter(longs, pL).length} ${pD(0.5)} ${pI(1)} ${pL(2)} ${sB()} ${temper.float64ToString(sD())} ${sI()} ${sL()} ${temper.listFilter(longs, maybeL == null ? ((int n2) => true) : maybeL).length} ${temper.listFilter(longs, noL == null ? ((int n3) => true) : noL).length}',
  );
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final Counter counter = makeCounter(10);
  counter();
  print('count ${counter()}');
  final Counter other = makeCounter(0);
  print('other ${other()} count ${counter()}');
  final IntOp addTwo = twice(addOne);
  print('twice ${addTwo(5)} ${applyTo(addOne, 1)}');
  print('triple ${applyTo(Scaler.triple, 4)} ${twice(Scaler.triple)(2)}');
  final List<int> doubled =
      temper.listMap(ns, (int n) => temper.int32Mul(n, 2));
  final List<int> big = temper.listFilter(doubled, (int n) => n > 4);
  print(temper.listJoin(big, ', ', (int n) => '$n'));
  final List<int> order =
      temper.listSorted(ns, (int a, int b) => (a - b).toSigned(32));
  print(temper.listJoin(order, ' ', (int n) => '$n'));
  var total = 0;
  final int length = ns.length;
  var i2 = 0;
  while (i2 < length) {
    final int n = temper.listGet(ns, i2);
    i2 = (i2 + 1).toSigned(32);
    total = (total + n).toSigned(32);
  }
  print('total $total');
  final button = Button('hits', makeCounter(0));
  button.press();
  print(button.press());
  final makers = <Counter>[];
  {
    var i = 0;
    while (i < 3) {
      final int k = temper.int32Mul(i, 10);
      makers.add(() => k);
      i = (i + 1).toSigned(32);
    }
  }
  print(temper.listJoin(makers, ' ', (Counter c) => '${c()}'));
  drive(
    5,
    () => temper.Generator<temper.Empty>(() sync* {
      final fs = <Counter>[];
      {
        var i = 0;
        while (i < 3) {
          final int j = temper.int32Mul(i, 10);
          fs.add(() => j);
          yield temper.empty;
          fs.add(() => (j + 1).toSigned(32));
          i = (i + 1).toSigned(32);
        }
      }
      print(temper.listJoin(fs, ' ', (Counter c) => '${c()}'));
      yield temper.empty;
    }),
  );
  print('sum ${sumFrom(ns, 4)} doubles ${doubles('bookkeeper')}');
  print('climb ${climb(0)} ${climb(1)}');
  final gate = Gate();
  print('gate ${gate.allows(0)} ${gate.passed(4)}');
  gate.check = (int x) => (x - 1).toSigned(32);
  print('gate ${gate.allows(1)} ${gate.allows(2)} ${gate.passed(4)}');
  final int? none = gate.allows(0) ? 3 : null;
  print(
    '${stringIsPalindrome('step on no pets')} ${stringIsPalindrome('steps')}',
  );
  print(
    '${intOrZero(none)} ${listFirstOr<int>(const <int>[4, 5], 0)} ${listFirstOr<String>(const <String>['x'], '-')}',
  );
  print('${stringPadded('ab', 2)} ${stringPadded('ab', 1, '*')}');
  print('${gate.passed(4)} ${gatePassed(gate, 'gate')}');
  final List<String> tags = temper.listMap(ns, (int n) => '<$n>');
  final String digits =
      temper.listReduceFrom(ns, '', (String s, int n) => '$s$n');
  _named = temper.mapOf<String, int>(
    temper.listOf(
      <MapEntry<String, int>>[
        MapEntry<String, int>('a', 1),
        MapEntry<String, int>('b', 2),
      ],
    ),
  );
  final List<String> entries =
      temper.mapToListWith(_named, (String k, int v) => '$k=$v');
  print(
    '${temper.listGet(tags, 0)}${temper.listGet(tags, 4)} $digits ${temper.listJoin(entries, ',', (String e) => e)}',
  );
  final String hashed =
      listFirstThrough<int, String>(const <int>[3], (int n) => '#$n');
  final int bumped = listFirstThrough<int, int>(
    const <int>[3],
    (int n) => (n + 1).toSigned(32),
  );
  print('$hashed $bumped ${listFirstOr<int>(const <int>[4, 5], 0)}');
  final Step viaStep = addTwo;
  final IntOp backToOp = viaStep;
  final Step stepRef = addOne;
  final Mapping<int, int> mapping = stepRef;
  final Mapping<int, int> explicit = viaStep;
  print(
    'converted ${viaStep(1)} ${backToOp(2)} ${applyTo(stepRef, 4)} ${mapping(5)} ${explicit(6)}',
  );
  final List<int> odd = kept(ns, (int n) => n.remainder(2) == 1);
  final List<int> down = ordered(ns, (int a, int b) => (b - a).toSigned(32));
  final int sum = summed(ns, (int a, int n) => (a + n).toSigned(32));
  final List<String> pairs = shown(_named, (String k, int v) => '$k$v');
  final int Function(int left, int right) reversed = backwards;
  final IntOrder viaOrder = reversed;
  final List<int> back = ordered(ns, viaOrder);
  final IntOp widened = (int x) => orZero(x);
  final MaybeInt maybeRef = (int n) => addOne(n);
  MaybeInt maybeVal;
  final IntOp f = widened;
  maybeVal = (int n) => f(n);
  _seen = '';
  visited(_named, (String k, int v) {
    _seen = '$_seen$k';
  });
  print(
    'roles ${temper.listJoin(odd, ',', (int n) => '$n')} ${temper.listGet(down, 0)} $sum ${temper.listJoin(pairs, ',', (String e) => e)} $_seen ${viaOrder(1, 2)} ${temper.listGet(back, 0)}',
  );
  print('adapted ${orZero(4)} ${orLess(maybeRef, 1)} ${orLess(maybeVal, 2)}');
  primitiveRoles();
  final Pred positive = (int x) => x > 0;
  final IntOp doubler = (int x) => temper.int32Mul(x, 2);
  _consumed = 0;
  final void Function(int item) consume = (int n) {
    _consumed = (_consumed + n).toSigned(32);
  };
  final IntOp? maybeDouble = positive(1) ? doubler : null;
  if (maybeDouble != null) {
    print(
      'module ${positive(2)} ${doubler(3)} ${maybeDouble(4)} ${maybeDouble(5)}',
    );
  }
  consume(1);
  consume(2);
  final String Function(int item) shownAs = (int n) => 'n$n';
  final int Function(int item) plusOne = addOne;
  final int Function(int left, int right) cmp =
      (int a, int b) => (a - b).toSigned(32);
  print(
    'applied ${positive(-1)} ${doubler(6)} $_consumed ${shownAs(7)} ${applied(plusOne, 8)} ${plusOne(9)} ${cmp(1, 2)} ${tinyOrNot((double x) => x.compareTo(1.0) < 0)}',
  );
  _tallyNow = Tally(1);
  Counter boundEarly;
  final Tally receiver = _tallyNow;
  boundEarly = () => receiver.get();
  _tallies = 0;
  Counter fromNext;
  final Tally receiver2 = nextTally();
  fromNext = () => receiver2.get();
  retally();
  print(
    'bound ${boundEarly()} ${_tallyNow.get()} ${boundLocal()} $_tallies ${fromNext()} ${fromNext()} $_tallies',
  );
  final int earlyFactorial = factorialOf(5);
  print(
    'declared $earlyFactorial ${halfOf(9)} ${applyTo(halfOf, 7)} ${twice(factorialOf)(3)} ${untypedLocal()}',
  );
  final List<String> solvedShown =
      temper.listMap(const <int>[1, 22], (int n) => '$n');
  final List<String> marked =
      temper.listMap(const <int>[3, 4], (int x) => '$x!');
  print(
    'solved ${temper.listGet(solvedShown, 1)} ${solvedLocal()} ${temper.listGet(marked, 0)}',
  );
  print(
    'itself ${selfCalled(4)} ${selfCalled(3)} ${evenAtTop(4)} ${oddAtTop(3)} ${selfReferring()}',
  );
  final IntCheck picked =
      checkOf(null)(6) ? ((int n) => n < 0) : ((int n) => n > 0);
  final IntOp sameLiteral = same<IntOp>((int x) => (x + 2).toSigned(32));
  final IntOp sameRef = same(addOne);
  print(
    'branches ${checkOf(null)(6)} ${checkOf(selfCalled)(3)} ${picked(-1)} ${sameLiteral(1)} ${sameRef(1)} ${pickedHere(false)}',
  );
  final climber = Climber(3);
  print('this ${climber.evens()} ${climber.odds(1)} ${climber.ping(3)}');
  _voided = 0;
  final void Function(int item) pureLast = (int n) {
    _voided = (_voided + n).toSigned(32);
  };
  final void Function(String item) compared = (String s) {};
  final void Function(String key, int value) emptyKey = (String k, int v) {};
  final void Function(int item) calledLast = (int n) => bumpedBy(n);
  final void Function(int item) shortCut = (int n) {
    if (n > 0) {
      bumpedBy(n);
    }
  };
  final void Function(int item) branchedLast = (int n) {
    if (n > 0) {
      bumpedBy(n);
    }
  };
  pureLast(1);
  compared('x');
  emptyKey('', 1);
  calledLast(10);
  shortCut(-1);
  shortCut(100);
  branchedLast(1000);
  final List<int> list = const <int>[1, 2];
  final int length2 = list.length;
  var i3 = 0;
  while (i3 < length2) {
    final int n2 = temper.listGet(list, i3);
    i3 = (i3 + 1).toSigned(32);
  }
  final List<int> list2 = const <int>[20000, 0];
  final int length3 = list2.length;
  var i4 = 0;
  while (i4 < length3) {
    final int n3 = temper.listGet(list2, i4);
    i4 = (i4 + 1).toSigned(32);
    bumpedBy(n3);
  }
  print('voided $_voided');
  final Object anyPositive = positive;
  final List<Object> mixed =
      temper.listOf(<Object>[positive, 1, 'two', doubler]);
  final Map<String, Object> anyMap = temper.mapOf<String, Object>(
    temper.listOf(
      <MapEntry<String, Object>>[MapEntry<String, Object>('p', anyPositive)],
    ),
  );
  final Object? maybeAny = maybeDouble;
  final int? maybeInt = positive(2) ? 3 : null;
  final Object? maybeAnyInt = maybeInt;
  print(
    'any ${mixed.length} ${anyMap.length} ${maybeAny != null} ${maybeAnyInt != null}',
  );
  final Flip<int, String> flip = (String s) {
    if (s == 'abc') {
      return 3;
    } else {
      return 0;
    }
  };
  final Tagged<bool> tag = (int x) => (x + 1).toSigned(32);
  final Namer<Dog> namer = (Dog d) => '<${d.name}>';
  final Flip<String, int> shownInt = (int i) => '$i';
  print(
    'shapes ${flipped(flip)} ${tagged<bool>(tag)} ${tagged<String>((int x) => temper.int32Mul(x, 5))} ${TagBox().run<bool>(tag)} ${nameWith(namer, Dog('rex'))} ${shownInt(5)}',
  );
  specialized();
}
