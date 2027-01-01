// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

T identity<T>(T x) {
  $init();
  return x;
}

bool isPresent<T>(T? x) {
  $init();
  return x != null;
}

MapEntry<A, B> pairOf<A, B>(A a, B b) => MapEntry<A, B>(a, b);

List<T> single<T>(T x) {
  $init();
  return temper.listOf(<T>[x]);
}

List<T> nothing<T>() {
  $init();
  return temper.listOf(<T>[]);
}

typedef Same<T> = T Function(T x);
typedef IntOp = int Function(int x);

final class Box<T> {
  final T value;

  const Box(this.value);

  MapEntry<T, U> pairWith<U>(U other) => MapEntry<T, U>(value, other);

  Box<R> mapped<R>(R Function(T item) f) => Box<R>(f(value));

  T Function(T item) selfMapper() => (T item) => identity(item);

  MapEntry<T, U> Function(U item) pairer<U>() => (U item) => pairWith(item);
}

final class Boxes {
  static Box<U> wrap<U>(U x) => Box<U>(x);
}

final class Holder {
  final IntOp op;
  final Same<String> same;

  const Holder(this.op, this.same);
}

final class Twin<T> {
  final T Function(T item) f;

  const Twin(this.f);
}

int apply(IntOp f, int x) => f(x);

T twice<T>(T Function(T item) f, T x) => f(f(x));

T Function(T item) sameOf<T>() => (T item) => identity(item);

List<T> keepAll<T>(List<T> xs) {
  T f(T item) => identity(item);
  return temper.listMap(xs, f);
}

int orLess(int Function(int item)? f, int x) {
  if (f != null) {
    return f(x);
  } else {
    return -1;
  }
}

late final int Function(int item) _ofInt;

int Function(int item) get ofInt {
  $init();
  return _ofInt;
}

int incr(int n) => (n + 1).toSigned(32);

int lifted(int Function(int item) f, int x) => f(x);

T Function(T item)? maybeOf<T>(bool keep) {
  if (keep) {
    return (T item) => identity(item);
  } else {
    return null;
  }
}

List<T Function(T item)> allOf<T>() {
  return temper.listOf(
    <T Function(T item)>[
      (T item) => identity(item),
      (T item2) => identity(item2),
    ],
  );
}

final class Pack<T> {
  final List<T Function(T item)> fs;
  T Function(T item)? last;

  Pack(this.fs, this.last);
}

final class Cell<T> {
  T value;

  Cell(this.value);
}

typedef IntLift = int Function(int Function(int item) f);

void nestedRoles() {
  final int Function(int item) plus = incr;
  final List<int Function(int item)> ops =
      temper.listOf(<int Function(int item)>[plus, ofInt, incr]);
  final int Function(int item) first = temper.listGet(ops, 0);
  final Map<String, int Function(int item)> byName = temper.mapOf<String, int Function(int item)>(
    temper.listOf(
      <MapEntry<String, int Function(int item)>>[
        MapEntry<String, int Function(int item)>('plus', plus),
        MapEntry<String, int Function(int item)>('same', ofInt),
      ],
    ),
  );
  final int Function(int item) fallback = temper.mapGetOr(byName, 'none', plus);
  final List<int Function(int item)> fromList = allOf<int>();
  final int Function(int item)? maybeInt = maybeOf<int>(true);
  final int Function(int item)? noneInt = maybeOf<int>(false);
  final int Function(int item)? mine = plus;
  final pack = Pack<int>(temper.listOf(<int Function(int item)>[plus]), null);
  pack.last = plus;
  final held = Box<int Function(int item)>(plus);
  final cell = Cell<int Function(int item)>(ofInt);
  cell.value = plus;
  int lift(int Function(int item) f) => f(30);
  int liftNamed(int Function(int item) f2) => f2(31);
  int Function(int item) give() => plus;
  final List<int> ones =
      temper.listMap(ops, (int Function(int item) f3) => f3(1));
  var total = 0;
  final int length = ops.length;
  var i = 0;
  while (i < length) {
    final int Function(int item) f4 = temper.listGet(ops, i);
    i = (i + 1).toSigned(32);
    total = (total + f4(2)).toSigned(32);
  }
  print(
    'nested ${temper.listGet(ops, 1)(20)} ${first(21)} ${lifted(temper.listGet(ops, 2), 22)} ${temper.mapGetOr(byName, 'plus', ofInt)(23)} ${fallback(24)} ${temper.listGet(fromList, 0)(25)}',
  );
  print(
    'nested ${orLess(maybeInt, 26)} ${orLess(noneInt, 27)} ${orLess(mine, 28)} ${temper.listGet(pack.fs, 0)(29)} ${orLess(pack.last, 30)} ${held.value(33)} ${lifted(held.value, 34)}',
  );
  print(
    'nested ${lift(plus)} ${liftNamed(plus)} ${give()(32)} ${temper.listJoin(ones, ',', (int n) => '$n')} $total ${cell.value(35)} ${temper.listGet(single(plus), 0)(40)}',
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
  final String Function(String item) m = (String item) => identity(item);
  final IntOp op = (int x) => identity(x);
  final bool Function(int item) present = (int item) => isPresent<int>(item);
  final MapEntry<String, int> Function(String key, int value) pairs2 =
      (String key, int value) => pairOf(key, value);
  final List<int> Function(int item) one = (int item) => single(item);
  final List<String> Function() none = () => nothing<String>();
  final int Function(int item) explicit = (int item) => identity(item);
  final int Function(int item)? maybe = (int item) => identity(item);
  print(
    'lets ${m('a')} ${op(1)} ${present(2)} ${pairs2('k', 3).key} ${temper.listGet(one(4), 0)} ${none().length} ${explicit(5)} ${orLess(maybe, 6)}',
  );
  final holder = Holder((int x) => identity(x), (String x) => identity(x));
  final List<IntOp> ops = temper.listOf(<IntOp>[(int x) => identity(x), op]);
  print(
    'places ${apply((int x) => identity(x), 7)} ${holder.op(8)} ${holder.same('h')} ${temper.listGet(ops, 0)(9)} ${sameOf<int>()(10)} ${twice<int>((int item) => identity(item), 11)}',
  );
  _ofInt = sameOf<int>();
  final int Function(int item) boxed = Box<int>(4).selfMapper();
  final twin = Twin<int>(_ofInt);
  final int Function(int item) fromField = twin.f;
  print(
    'instantiated ${_ofInt(13)} ${boxed(14)} ${twin.f(15)} ${fromField(16)} ${twice(sameOf<int>(), 17)} ${temper.float64ToString(Box<double>(2.5).selfMapper()(1.5))}',
  );
  final List<int> ns = const <int>[1, 2, 3];
  final List<int> same = temper.listMap(ns, (int item) => identity(item));
  final List<String> kept = keepAll<String>(const <String>['x', 'y']);
  final List<Box<int>> wrapped =
      temper.listMap(ns, (int item) => Boxes.wrap(item));
  print(
    'generic calls ${temper.listJoin(same, ',', (int n) => '$n')} ${temper.listJoin(kept, ',', (String s) => s)} ${temper.listGet(wrapped, 2).value}',
  );
  final Same<String> s = (String x) => identity(x);
  final String Function(String item) back = s;
  final Same<int> direct = (int arg0) => identity(arg0);
  final Same<bool> inferred = (bool arg0) => identity(arg0);
  print('converted ${back('b')} ${direct(12)} ${inferred(true)}');
  final Box<int> Function(int item) wrap = (int item) => Boxes.wrap(item);
  final box = Box<String>('v');
  MapEntry<String, int> Function(int item) pairs;
  final Box<String> receiver = box;
  pairs = (int item) => receiver.pairWith(item);
  final MapEntry<String, bool> Function(bool item) pairer = box.pairer<bool>();
  print(
    'methods ${wrap(13).value} ${Boxes.wrap(14).value} ${pairs(15).key}${pairs(15).value} ${box.pairWith(16).value} ${box.mapped<String>((String item) => identity(item)).value} ${box.selfMapper()('w')} ${pairer(true).value}',
  );
  nestedRoles();
}
