// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class Holder<T> {
  T get held;
}

final class Box<T> implements Holder<T> {
  final T value;

  const Box(this.value);

  @override
  T get held => value;

  MapEntry<T, int> pairWith(int other) => MapEntry<T, int>(value, other);

  TOut applied<TOut>(TOut Function(T item) f) => f(value);
}

final class Named {
  final String name;

  const Named(this.name);
}

final class Counter {
  int n;

  Counter(this.n);
}

final class Shelf<T extends Named> {
  final List<T> items;

  const Shelf(this.items);

  String? firstName() {
    if (items.isEmpty) {
      return null;
    } else {
      return temper.listGet(items, 0).name;
    }
  }

  int tally<TName extends Named>(int extra) =>
      (items.length + extra).toSigned(32);
}

abstract mixin class Scene {}

final class Stage implements Scene {}

T tagged<S extends Scene, T>(T x) => x;

int countOf<T>(int n) {
  final b = <T>[];
  return (b.length + n).toSigned(32);
}

T relayed<S extends Scene, T>(T x) => tagged<S, T>(x);

MapEntry<A, List<B>> halfPair<A, B>(A a) =>
    MapEntry<A, List<B>>(a, temper.listOf(<B>[]));

T? opt<T>(T? x) => x;

int scaled<T>(T x, int Function(T item) f, [int? scale]) {
  scale ??= 1;
  return temper.int32Mul(f(x), scale);
}

String joined<A, B>(A a, B b, String Function(A key, B value) f) => f(a, b);

bool noneIn(int length) => length == 0;

T first<T>(List<T> items, T fallback) {
  $init();
  if (noneIn(items.length)) {
    return fallback;
  } else {
    return temper.listGet(items, 0);
  }
}

T held<T>(Holder<T> h) => h.held;

int total(List<int> ns) {
  var sum = 0;
  var i = 0;
  while (i < ns.length) {
    sum = (sum + temper.listGet<int>(ns, i)).toSigned(32);
    i = (i + 1).toSigned(32);
  }
  return sum;
}

int scenes(List<Scene> xs) => xs.length;

void indexed() {
  final counts = <int>[];
  counts.add(1);
  counts.add(10);
  var at = 0;
  final int k = at;
  temper.listSet(counts, k, (temper.listGet(counts, k) + 4).toSigned(32));
  temper.listSet(counts, 1, temper.int32Mul(temper.listGet(counts, 1), 3));
  int was;
  int k2;
  final int t = at;
  at = (t + 1).toSigned(32);
  k2 = t;
  final int t2 = temper.listGet(counts, k2);
  temper.listSet(counts, k2, (t2 + 1).toSigned(32));
  was = t2;
  int pre;
  final int k3 = at;
  final int t3 = (temper.listGet(counts, k3) + 1).toSigned(32);
  temper.listSet(counts, k3, t3);
  pre = t3;
  int post;
  final int t4 = temper.listGet(counts, 0);
  temper.listSet(counts, 0, (t4 - 1).toSigned(32));
  post = t4;
  int down;
  final int t5 = (temper.listGet(counts, 0) - 1).toSigned(32);
  temper.listSet(counts, 0, t5);
  down = t5;
  print('$was $pre $post $down $at');
}

void both() {
  var x = 1;
  var y = 10;
  final int t1 = x;
  x = (t1 + 1).toSigned(32);
  final int t21 = y;
  y = (t21 + 1).toSigned(32);
  final int locals = (t1 + t21).toSigned(32);
  final p = Counter(100);
  final q = Counter(1000);
  final int t31 = p.n;
  p.n = (t31 + 1).toSigned(32);
  final int t41 = q.n;
  q.n = (t41 + 1).toSigned(32);
  final int fields = (t31 + t41).toSigned(32);
  final int t51 = p.n;
  p.n = (t51 + 1).toSigned(32);
  final int t6 = p.n;
  p.n = (t6 + 1).toSigned(32);
  final int same = (t51 + t6).toSigned(32);
  final a = <int>[];
  a.add(3);
  final b = <int>[];
  b.add(30);
  var i = 0;
  final int k1 = i;
  final int t7 = temper.listGet(a, k1);
  temper.listSet(a, k1, (t7 + 1).toSigned(32));
  final int k21 = i;
  final int t8 = temper.listGet(b, k21);
  temper.listSet(b, k21, (t8 + 1).toSigned(32));
  final int items = (t7 + t8).toSigned(32);
  print(
    '$locals $x $y $fields $same ${p.n} ${q.n} $items ${temper.listGet(a, 0)} ${temper.listGet(b, 0)}',
  );
}

late final Map<String, int> _tally;

Map<String, int> get tally {
  $init();
  return _tally;
}

/// Throws a [temper.MissingKey].
int bump(String key) {
  tally[key] = (temper.mapGet(tally, key) - 1).toSigned(32);
  int before;
  final int t = temper.mapGet(tally, key);
  tally[key] = (t + 1).toSigned(32);
  before = t;
  int after;
  final int t2 = (temper.mapGet(tally, key) + 1).toSigned(32);
  tally[key] = t2;
  after = t2;
  return (before + after).toSigned(32);
}

bool firstSame(List<int> a, List<int> b) =>
    temper.listGet(a, 0) == temper.listGet(b, 0);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<int> ns = const <int>[1, 2, 3];
  final List<int> none = const <int>[];
  print('${total(ns)} ${first<int>(ns, 0)} ${first<int>(none, -1)}');
  print(first<String>(const <String>['a', 'b'], 'z'));
  final box = Box<String>('boxed');
  print(held<String>(box));
  final MapEntry<String, int> pair = box.pairWith(7);
  print('${pair.key} ${pair.value}');
  final shelf = Shelf<Named>(temper.listOf(<Named>[Named('ann'), Named('bo')]));
  final String? subject = shelf.firstName();
  print(subject == null ? 'none' : subject);
  final List<Named> noNames = const <Named>[];
  final empty = Shelf<Named>(noNames);
  final String? subject2 = empty.firstName();
  print(subject2 == null ? 'none' : subject2);
  final int n = (shelf.tally<Named>(1) + shelf.tally<Named>(2)).toSigned(32);
  print(
    '${tagged<Scene, int>(4)} ${tagged<Scene, String>('t')} ${countOf<Object>(3)} ${relayed<Stage, int>(5)} $n',
  );
  final MapEntry<int, List<Object>> half = halfPair<int, Object>(8);
  final MapEntry<String, List<Object>> halfToo = halfPair<String, Object>('h');
  print('${half.key} ${half.value.length} ${halfToo.key}');
  final Object? optNone = opt<Object>(null);
  final int? optSome = opt<int>(6);
  final string = '${optNone == null} ${optSome == null ? 0 : optSome} ';
  final String? subject3 = opt<String>(null);
  print('$string${subject3 == null ? '-' : subject3}');
  final int one = scaled<int>(2, (int y) => (y + 1).toSigned(32));
  final int two = scaled<int>(2, (int y) => temper.int32Mul(y, 2), 10);
  final String three = joined<int, String>(3, 's', (int a, String b) => '$a$b');
  final String four = box.applied<String>((String s) => '$s!');
  print('$one $two $three $four');
  final List<String> shown = temper.listMap(ns, (int x) => '<$x>');
  final String firstShown = temper.listGet(shown, 0);
  final String five = box.applied<String>((String s) => '$s?');
  print(
    '$firstShown ${temper.listJoin(shown, ',', (String s) => s)} $five ${scenes(temper.listOf(<Scene>[Stage()]))}',
  );
  final builder = <String>[];
  builder.add('x');
  builder.add('y');
  temper.listAddAt(builder, 'w', 0);
  print(
    '${builder.length} ${temper.listGet(builder, 0)} ${temper.listRemoveLast(builder)}',
  );
  final List<String> built = List<String>.unmodifiable(builder);
  print(
    '${built.length} ${temper.listGetOr(built, 5, '?')} ${temper.listGet(temper.listSlice(built, 1, 2), 0)}',
  );
  final Map<String, int> m = temper.mapOf<String, int>(
    temper.listOf(
      <MapEntry<String, int>>[
        MapEntry<String, int>('a', 1),
        MapEntry<String, int>('b', 2),
      ],
    ),
  );
  int t9;
  try {
    t9 = temper.mapGet(m, 'b');
  } on temper.MissingKey {
    t9 = -1;
  }
  final value1 = '$t9 ';
  int t10;
  try {
    t10 = temper.mapGet(m, 'c');
  } on temper.MissingKey {
    t10 = -1;
  }
  print('$value1$t10 ${m.containsKey('a')} ${m.length}');
  final mb = <String, int?>{};
  mb['q'] = 5;
  mb['n'] = null;
  final int? subject4 = temper.mapGetOr(mb, 'q', 0);
  final string2 = '${subject4 == null ? -2 : subject4} ';
  final int? subject5 = temper.mapGetOr(mb, 'n', 0);
  print('$string2${subject5 == null ? -2 : subject5} ${mb.containsKey('n')}');
  String? subject6;
  final int? subject7 = temper.mapRemove(mb, 'q');
  subject6 = subject7 == null ? null : '$subject7';
  print(subject6 == null ? 'null' : subject6);
  final int? subject8 = temper.mapGetOr(mb, 'z', null);
  final string3 = '${subject8 == null ? -3 : subject8} ';
  final String? subject9 = temper.listGetOr<String?>(built, 7, null);
  print('$string3${subject9 == null ? 'none' : subject9}');
  print('${temper.mapKeys(mb).length}');
  indexed();
  both();
  _tally = <String, int>{};
  _tally['k'] = 2;
  int t11;
  try {
    t11 = bump('k');
  } on temper.MissingKey {
    t11 = -1;
  }
  final string5 = '$t11 ';
  int t12;
  try {
    t12 = bump('z');
  } on temper.MissingKey {
    t12 = -1;
  }
  final string4 = '$string5$t12 ';
  int t13;
  try {
    t13 = temper.mapGet(_tally, 'k');
  } on temper.MissingKey {
    t13 = -1;
  }
  print('$string4$t13');
  print(
    '${firstSame(const <int>[1000], const <int>[1000])} ${firstSame(const <int>[1000], const <int>[7])}',
  );
}
