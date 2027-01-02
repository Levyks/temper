// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

final class Entry {
  final int id;
  final int group;

  const Entry(this.id, this.group);

  @override
  String toString() => '{ id: $id, group: $group }';
}

void mungeInts(List<int> ints) {
  final List<int> builder = List<int>.of(ints);
  temper.listSort(builder, (int a, int b) => (a - b).toSigned(32));
  print(
    temper.listJoin(
      temper.listSorted(ints, (int a2, int b2) => (a2 - b2).toSigned(32)),
      ', ',
      (int a3) => '$a3',
    ),
  );
  print(temper.listJoin(builder, ', ', (int a4) => '$a4'));
}

void mungeFloats(List<double> floats) {
  final List<double> builder = List<double>.of(floats);
  int compareFloats(double a, double b) =>
      temper.float64ToInt32Unsafe((a - b).sign);
  temper.listSort(builder, compareFloats);
  print(
    temper.listJoin(
      temper.listSorted(floats, compareFloats),
      ', ',
      (double a2) => temper.float64ToString(a2),
    ),
  );
  print(
    temper.listJoin(builder, ', ', (double a3) => temper.float64ToString(a3)),
  );
}

final class Item {
  final int key;
  final int index;

  const Item(this.key, this.index);
}

final class Random {
  int _seed;

  Random(int seed) : _seed = seed;

  int next(int limit) {
    _seed = (_seed * 16807).remainder(2147483647);
    final int value = temper.intMod(_seed, limit);
    return value.toSigned(32);
  }

  int get state => _seed;
}

final List<String> shapeNames = const <String>[
  'descending_big',
  'descending_rest',
  'dups',
  'equal',
  'nearly',
  'random',
  'reversed',
  'reversed_dups',
  'sawtooth',
  'sorted',
  'sorted_tail',
  'swapped',
];

int shapeKey(String name, int n, int i, Random random) {
  final int key = name == 'descending_big'
      ? i == (n - 1).toSigned(32) ? n : ((n - 1).toSigned(32) - i).toSigned(32)
      : name == 'descending_rest'
          ? i < (temper.int32Mul(2, n) ~/ 3).toSigned(32)
              ? ((n - 1).toSigned(32) - i).toSigned(32)
              : random.next((n + 1).toSigned(32))
          : name == 'dups'
              ? random.next(4)
              : name == 'equal'
                  ? 7
                  : name == 'nearly'
                      ? n > 1 && i == (n - 1).toSigned(32) ? 0 : (i + 1).toSigned(32)
                      : name == 'random'
                          ? random.next((n + 1).toSigned(32))
                          : name == 'reversed'
                              ? ((n - 1).toSigned(32) - i).toSigned(32)
                              : name == 'reversed_dups'
                                  ? (((n - 1).toSigned(32) - i).toSigned(32) ~/ 3).toSigned(32)
                                  : name == 'sawtooth'
                                      ? (i + 1).toSigned(32).remainder(5)
                                      : name == 'sorted'
                                          ? (i + 1).toSigned(32)
                                          : name == 'sorted_tail'
                                              ? i >= (n - 3).toSigned(32)
                                                  ? random.next((n + 1).toSigned(32))
                                                  : (i + 1).toSigned(32)
                                              : name == 'swapped'
                                                  ? i == ((n ~/ 2).toSigned(32) - 1).toSigned(32)
                                                      ? (i + 2).toSigned(32)
                                                      : i == (n ~/ 2).toSigned(32) && i > 0 ? i : (i + 1).toSigned(32)
                                                  : temper.panic();
  return key;
}

List<Item> shapeItems(String name, int n, Random random) {
  final items = <Item>[];
  var i = 0;
  while (i < n) {
    items.add(Item(shapeKey(name, n, i, random), i));
    i = (i + 1).toSigned(32);
  }
  return List<Item>.unmodifiable(items);
}

List<Item> reference(List<Item> items) {
  var most = 0;
  {
    final int length = items.length;
    var i = 0;
    while (i < length) {
      final Item item = temper.listGet(items, i);
      i = (i + 1).toSigned(32);
      most = math.max<int>(most, item.key);
    }
  }
  final starts = <int>[];
  {
    var k = 0;
    while (k <= (most + 1).toSigned(32)) {
      starts.add(0);
      k = (k + 1).toSigned(32);
    }
  }
  {
    final int length = items.length;
    var i = 0;
    while (i < length) {
      final Item item = temper.listGet(items, i);
      i = (i + 1).toSigned(32);
      temper.listSet(
        starts,
        (item.key + 1).toSigned(32),
        (temper.listGet(starts, (item.key + 1).toSigned(32)) + 1).toSigned(32),
      );
    }
  }
  {
    var k = 1;
    while (k <= (most + 1).toSigned(32)) {
      temper.listSet(
        starts,
        k,
        (temper.listGet(starts, k) +
            temper.listGet<int>(starts, (k - 1).toSigned(32))).toSigned(32),
      );
      k = (k + 1).toSigned(32);
    }
  }
  final List<Item> out = List<Item>.of(items);
  {
    final int length = items.length;
    var i = 0;
    while (i < length) {
      final Item item = temper.listGet(items, i);
      i = (i + 1).toSigned(32);
      temper.listSet(out, temper.listGet(starts, item.key), item);
      temper.listSet(
        starts,
        item.key,
        (temper.listGet(starts, item.key) + 1).toSigned(32),
      );
    }
  }
  return List<Item>.unmodifiable(out);
}

bool sameOrder(List<Item> got, List<Item> want) {
  if (got.length != want.length) {
    return false;
  }
  var i = 0;
  while (i < want.length) {
    if (temper.listGet(got, i).index != temper.listGet(want, i).index) {
      return false;
    }
    i = (i + 1).toSigned(32);
  }
  return true;
}

bool checkSorts(
  String what,
  List<Item> items,
  int Function(Item left, Item right) compare,
) {
  final List<Item> want = reference(items);
  final List<Item> builder = List<Item>.of(items);
  var ok = true;
  if (!sameOrder(temper.listSorted(items, compare), want)) {
    print('$what: List sorted differs');
    ok = false;
  }
  if (!sameOrder(temper.listSorted(builder, compare), want)) {
    print('$what: ListBuilder sorted differs');
    ok = false;
  }
  if (!sameOrder(builder, items)) {
    print('$what: sorted changed its input');
    ok = false;
  }
  temper.listSort(builder, compare);
  if (!sameOrder(builder, want)) {
    print('$what: ListBuilder sort differs');
    ok = false;
  }
  return ok;
}

late final Random _random;

Random get random {
  $init();
  return _random;
}

void bySign(String label, int Function(Item left, Item right) compare) {
  var ok = true;
  final int length = shapeNames.length;
  var i = 0;
  while (i < length) {
    final String name = temper.listGet(shapeNames, i);
    i = (i + 1).toSigned(32);
    final List<int> list = const <int>[2, 13, 100, 1000];
    final int length2 = list.length;
    var i2 = 0;
    while (i2 < length2) {
      final int n = temper.listGet(list, i2);
      i2 = (i2 + 1).toSigned(32);
      if (!checkSorts(
        '$name $n by $label',
        shapeItems(name, n, random),
        compare,
      )) {
        ok = false;
      }
    }
  }
  if (ok) {
    print('by $label ok');
  }
}

int millionsApart(Item a, Item b) =>
    temper.int32Mul((a.key - b.key).toSigned(32), 1000000);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<Entry> entries = List<Entry>.of(
    temper.listOf(
      <Entry>[
        Entry(0, 0),
        Entry(1, 1),
        Entry(2, 2),
        Entry(3, 0),
        Entry(4, 1),
        Entry(5, 2),
        Entry(6, 0),
        Entry(7, 1),
        Entry(8, 2),
      ],
    ),
  );
  final List<Entry> sortedEntries = temper.listSorted(
    entries,
    (Entry a, Entry b) => (a.group - b.group).toSigned(32),
  );
  print(temper.listJoin(sortedEntries, '\n', (Entry a) => a.toString()));
  print(temper.listGet(entries, 1).toString());
  temper.listSort(
    entries,
    (Entry a, Entry b) => (a.group - b.group).toSigned(32),
  );
  print(temper.listJoin(entries, '\n', (Entry a) => a.toString()));
  mungeInts(const <int>[2, 1]);
  mungeFloats(const <double>[3.4, 1.2]);
  final first = Random(1172);
  final firstValues = <int>[];
  var i = 0;
  while (i < 5) {
    firstValues.add(first.next(1000));
    i = (i + 1).toSigned(32);
  }
  print('prng ${temper.listJoin(firstValues, ', ', (int a) => '$a')}');
  final sizes = <int>[];
  var n = 0;
  while (n <= 40) {
    sizes.add(n);
    n = (n + 1).toSigned(32);
  }
  temper.listAddAll(sizes, const <int>[63, 64, 65, 100, 257, 1000, 3001]);
  _random = Random(1172);
  final int length = shapeNames.length;
  var i2 = 0;
  while (i2 < length) {
    final String name = temper.listGet(shapeNames, i2);
    i2 = (i2 + 1).toSigned(32);
    var passed = 0;
    final List<int> list = List<int>.unmodifiable(sizes);
    final int length2 = list.length;
    var i3 = 0;
    while (i3 < length2) {
      final int n2 = temper.listGet(list, i3);
      i3 = (i3 + 1).toSigned(32);
      final bool ok = checkSorts(
        '$name $n2',
        shapeItems(name, n2, _random),
        (Item a, Item b) => (a.key - b.key).toSigned(32),
      );
      if (ok) {
        passed = (passed + 1).toSigned(32);
      }
    }
    print('$name: $passed sizes ok');
  }
  bySign(
    'Int difference * 1',
    (Item a, Item b) => (a.key - b.key).toSigned(32),
  );
  bySign('Int difference * 1000000', millionsApart);
  bySign(
    'Float64 difference * 0.25',
    (Item a, Item b) => temper.float64ToInt32Unsafe(
      ((a.key.toDouble() - b.key.toDouble()) * 0.25).sign,
    ),
  );
  print('prng ends at ${_random.state}');
}
