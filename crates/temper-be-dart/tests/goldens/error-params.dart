// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/regex.dart' as regex;

sealed class ErrorParamsException extends temper.TemperException {}

final class Missing extends ErrorParamsException {
  final String key;

  Missing(this.key);

  @override
  String get message => 'missing (key: $key)';
}

/// Throws a [Missing].
int find(String key) {
  if (key == 'one') {
    return 1;
  }
  if (key == 'two') {
    return 2;
  }
  throw Missing(key);
}

List<R> mapAll<T, R>(List<T> xs, R Function(T item) f) {
  final out = <R>[];
  final int length = xs.length;
  var i = 0;
  while (i < length) {
    final T x = temper.listGet(xs, i);
    i = (i + 1).toSigned(32);
    out.add(f(x));
  }
  return List<R>.unmodifiable(out);
}

/// Throws a [Missing].
List<int> found(List<String> keys) =>
    mapAll<String, int>(keys, (String k) => find(k));

String shown(List<String> keys) {
  List<int> ns;
  Missing? caught = null;
  List<int>? held = null;
  try {
    held = found(keys);
  } on Missing catch (failure) {
    caught = failure;
  }
  if (held == null) {
    final Missing e = caught!;
    return 'missing ${e.key}';
  } else {
    ns = held;
  }
  return temper.listJoin(ns, ',', (int n) => '$n');
}

/// Throws a [Missing].
int applied(int Function(int item) f, int n) => f(n);

int both(
  int Function(String item) a,
  int Function(String item) b,
  String key,
) => (a(key) + b(key)).toSigned(32);

final class Unknown extends ErrorParamsException {
  final String word;

  Unknown(this.word);

  @override
  String get message => 'unknown (word: $word)';
}

/// Throws a [Unknown].
int word(String key) {
  if (key == 'ten') {
    return 10;
  }
  throw Unknown(key);
}

String either(String key) {
  int n;
  ErrorParamsException? caught = null;
  int? held = null;
  try {
    held =
        both((String item) => find(item), (String item2) => word(item2), key);
  } on ErrorParamsException catch (failure) {
    caught = failure;
  }
  if (held == null) {
    final ErrorParamsException e = caught!;
    return e is Missing
        ? 'no ${e.key}'
        : e is Unknown ? 'unknown ${e.word}' : temper.panic();
  } else {
    n = held;
  }
  return '$n';
}

/// Throws a [Missing].
String parts(List<String> keys) {
  final List<String> found = temper.listFilter(keys, (String k) => find(k) > 1);
  final int total = temper.listReduceFrom(
    keys,
    0,
    (int n, String k2) => (n + find(k2)).toSigned(32),
  );
  return '${temper.listJoin(found, ',', (String k3) => k3)} $total ${temper.listJoin(keys, '+', (String k4) => '${find(k4)}')}';
}

final List<String> ks = const <String>['one', 'two', 'six'];

/// Throws a [Missing].
String reduced() {
  return temper.listReduce(ks, (String a, String b) {
    if (find(b) > 0) {
      return '$a$b';
    } else {
      return a;
    }
  });
}

/// Throws a [Missing].
List<String> sortedByKey() {
  return temper.listSorted(
    ks,
    (String a, String b) => (find(a) - find(b)).toSigned(32),
  );
}

/// Throws a [Missing].
void sortedHere() {
  final b = <String>[];
  temper.listAddAll(b, ks);
  temper.listSort(b, (String x, String y) => (find(y) - find(x)).toSigned(32));
}

/// Throws a [Missing].
void each() {
  final int length = ks.length;
  var i = 0;
  while (i < length) {
    final String k = temper.listGet(ks, i);
    i = (i + 1).toSigned(32);
    print('each ${find(k)}');
  }
}

/// Throws a [Missing].
void codes() {
  final string = 'ox';
  var i = 0;
  while (temper.stringHasIndex(string, i)) {
    final int c = temper.stringGet(string, i);
    i = temper.stringNext(string, i);
    print('code ${find(c == 111 ? 'one' : 'six')}');
  }
}

late final Map<String, int> _m;

Map<String, int> get m {
  $init();
  return _m;
}

/// Throws a [Missing].
void entries() {
  temper.mapForEach(m, (String k, int v) => print('entry $k $v'));
  temper.mapForEach(m, (String k2, int v2) => print('entry ${find(k2)} $v2'));
}

/// Throws a [Missing].
List<int> listed() =>
    temper.mapToListWith(m, (String k, int v) => (find(k) + v).toSigned(32));

/// Throws a [Missing].
List<int> built() {
  return List<int>.of(
    temper.mapToListWith(m, (String k, int v) => (find(k) + v).toSigned(32)),
  );
}

final class Holder {
  final int n;

  Holder(int Function(String item) f, String key) : n = f(key);
}

/// Throws a [Missing].
Holder holding(String key) => Holder(find, key);

List<T> mapTwice<T>(List<T> xs, T Function(T item) f) {
  final List<T> once = mapAll(xs, f);
  return temper.listMap(once, f);
}

/// Throws a [Missing].
int upToTwo(int n) {
  if (n > 2) {
    throw Missing('$n');
  }
  return (n + 1).toSigned(32);
}

typedef Step = int Function(int x);
typedef PlainStep = int Function(int x);

int runSteps(List<Step> steps, int x) {
  var t = 0;
  final int length = steps.length;
  var i = 0;
  while (i < length) {
    final Step s = temper.listGet(steps, i);
    i = (i + 1).toSigned(32);
    t = (t + s(x)).toSigned(32);
  }
  return t;
}

void addStep(List<Step> steps, Step f) {
  steps.add(f);
}

int applyPlain(PlainStep f, int x) => f(x);

int plusOne(int n) => (n + 1).toSigned(32);

/// Throws a [Missing].
String keyed(String text) {
  return regex.Repeat(
    regex.CodeSet(
      temper.listOf(<regex.CodePart>[regex.CodeRange(97, 122)]),
      false,
    ),
    1,
    null,
    false,
  ).compiled().replace(text, (regex.Match m) {
    print('seen ${m.full.value}');
    return '${find(m.full.value)}';
  });
}

String bracketed(regex.Match m) => '<${m.full.value}>';

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<int> doubled =
      mapAll<int, int>(const <int>[1, 2, 3], (int n) => temper.int32Mul(n, 2));
  final int Function(int item) safe = (int n) => (n + 1).toSigned(32);
  print('${temper.listJoin(doubled, ',', (int n) => '$n')} ${safe(1)}');
  List<int> named;
  try {
    named = mapAll<String, int>(const <String>['two', 'one'], find);
  } on Missing {
    named = const <int>[];
  }
  print(
    '${shown(const <String>['one', 'two'])} ${shown(const <String>['one', 'six', 'ten'])} ${named.length}',
  );
  int six;
  try {
    six = applied((int n) => temper.int32Mul(n, 3), 2);
  } on Missing {
    six = -1;
  }
  print('$six');
  int twelve;
  try {
    twelve = both(find, (String k) => 10, 'two');
  } on Missing {
    twelve = -1;
  }
  int lost;
  try {
    lost = both(find, find, 'six');
  } on Missing catch (e) {
    print('lost ${e.key}');
    lost = -1;
  }
  print('$twelve $lost');
  print('${either('one')} ${either('ten')}');
  String t1;
  try {
    t1 = parts(const <String>['one', 'two']);
  } on Missing {
    t1 = '?';
  }
  print(t1);
  String t2;
  try {
    t2 = parts(const <String>['one', 'six']);
  } on Missing catch (e2) {
    t2 = 'missing ${e2.key}';
  }
  print(t2);
  print(
    temper.listJoin(
      temper.listSorted(
        const <int>[3, 1, 2],
        (int a, int b) => (a - b).toSigned(32),
      ),
      ',',
      (int n) => '$n',
    ),
  );
  _m = temper.mapOf<String, int>(
    temper.listOf(
      <MapEntry<String, int>>[
        MapEntry<String, int>('one', 1),
        MapEntry<String, int>('six', 2),
      ],
    ),
  );
  final List<int> safeBuilt = List<int>.of(
    temper.mapToListWith(_m, (String k, int v) => temper.int32Mul(v, 10)),
  );
  safeBuilt.add(30);
  String t3;
  try {
    t3 = reduced();
  } on Missing {
    t3 = 'r';
  }
  int t4;
  try {
    t4 = sortedByKey().length;
  } on Missing {
    t4 = -1;
  }
  print('$t3 $t4');
  try {
    sortedHere();
  } on Missing {
    print('sort failed');
  }
  try {
    each();
  } on Missing {
    print('each failed');
  }
  try {
    codes();
  } on Missing {
    print('codes failed');
  }
  try {
    entries();
  } on Missing {
    print('entries failed');
  }
  int t5;
  try {
    t5 = listed().length;
  } on Missing {
    t5 = -2;
  }
  final string1 = '$t5 ';
  int t6;
  try {
    t6 = built().length;
  } on Missing {
    t6 = -3;
  }
  print('$string1$t6 ${temper.listJoin(safeBuilt, ',', (int n) => '$n')}');
  final held = Holder((String k) => 4, 'four');
  Holder? heldTwo;
  try {
    heldTwo = holding('two');
  } on Missing {
    heldTwo = null;
  }
  Holder? heldSix;
  try {
    heldSix = holding('six');
  } on Missing catch (e3) {
    print('missing ${e3.key}');
    heldSix = null;
  }
  final string2 = '${held.n} ';
  final int? subject = heldTwo == null ? null : heldTwo.n;
  final value1 = '$string2${subject == null ? -1 : subject} ';
  final int? subject2 = heldSix == null ? null : heldSix.n;
  print('$value1${subject2 == null ? -1 : subject2}');
  final List<int> bumped = temper.listMap(const <int>[1, 2], safe);
  final List<int> twice = mapTwice<int>(const <int>[1, 2], safe);
  List<int> failed;
  try {
    failed = mapTwice<int>(const <int>[1, 2], upToTwo);
  } on Missing catch (e4) {
    print('missing ${e4.key}');
    failed = const <int>[];
  }
  print(
    '${temper.listJoin(bumped, ',', (int n) => '$n')} ${temper.listJoin(twice, ',', (int n) => '$n')} ${failed.length}',
  );
  final List<Step> stepList =
      temper.listOf(<Step>[plusOne, (int n) => temper.int32Mul(n, 2)]);
  final stepBuilder = <Step>[];
  stepBuilder.add(plusOne);
  addStep(stepBuilder, (int n) => temper.int32Mul(n, 10));
  print(
    'steps ${runSteps(stepList, 3)} ${runSteps(List<Step>.unmodifiable(stepBuilder), 1)} ${stepBuilder.length}',
  );
  final failingSteps = <Step>[];
  addStep(failingSteps, (int n) => (find('three') + n).toSigned(32));
  int stepsFailed;
  try {
    stepsFailed = runSteps(List<Step>.unmodifiable(failingSteps), 0);
  } on Missing catch (e5) {
    print('missing ${e5.key}');
    stepsFailed = -1;
  }
  final PlainStep firstPlain = temper.listGet(stepBuilder, 0);
  final Step backToStep = firstPlain;
  final int Function(int item) asMapper = firstPlain;
  final List<int> mappedOnce = temper.listMap(const <int>[1, 2], firstPlain);
  final List<int> mappedKept = temper.listMap(const <int>[3], asMapper);
  final PlainStep mapperPlain = asMapper;
  print(
    'converted ${firstPlain(1)} ${applyPlain(firstPlain, 2)} ${backToStep(3)} ${runSteps(temper.listOf(<Step>[backToStep, firstPlain]), 0)} $stepsFailed',
  );
  print(
    'mapped ${temper.listJoin(mappedOnce, ',', (int n) => '$n')} ${temper.listGet(mappedKept, 0)} ${applyPlain(mapperPlain, 5)}',
  );
  String allKeyed;
  try {
    allKeyed = keyed('one+two');
  } on Missing {
    allKeyed = '?';
  }
  String noneKeyed;
  try {
    noneKeyed = keyed('one+six+ten');
  } on Missing catch (e6) {
    noneKeyed = 'missing ${e6.key}';
  }
  final String plain =
      regex.CodePoints('o').compiled().replace('two', (regex.Match m) => '0');
  print(
    '$allKeyed $noneKeyed $plain ${regex.CodePoints('w').compiled().replace('two', bracketed)}',
  );
}
