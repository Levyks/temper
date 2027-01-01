import 'dart:collection';

import 'errors.dart';

// A Temper `List` is a Dart `List` that can't be changed, and a
// `ListBuilder` a growable one. Walks read item 0, 1, 2, … while the
// index is less than the list's length at that moment, so a callback
// that changes the builder it walks sees its changes as they happen.

T listGet<T>(List<T> list, int index) => index >= 0 && index < list.length
    ? list[index]
    : indexOutOfBounds(index, list.length);

T listGetOr<T>(List<T> list, int index, T fallback) =>
    index >= 0 && index < list.length ? list[index] : fallback;

List<T> listFilter<T>(List<T> list, bool Function(T) test) {
  final kept = <T>[];
  for (var i = 0; i < list.length; i++) {
    final item = list[i];
    if (test(item)) kept.add(item);
  }
  return List<T>.unmodifiable(kept);
}

List<R> listMap<T, R>(List<T> list, R Function(T) transform) {
  final mapped = <R>[];
  for (var i = 0; i < list.length; i++) {
    mapped.add(transform(list[i]));
  }
  return List<R>.unmodifiable(mapped);
}

String listJoin<T>(
  List<T> list,
  String separator,
  String Function(T) toText,
) {
  final joined = StringBuffer();
  for (var i = 0; i < list.length; i++) {
    if (i > 0) joined.write(separator);
    joined.write(toText(list[i]));
  }
  return joined.toString();
}

T listReduce<T>(List<T> list, T Function(T, T) accumulate) =>
    listReduceFromIndex(list, listGet(list, 0), 1, accumulate);

R listReduceFrom<T, R>(
  List<T> list,
  R initial,
  R Function(R, T) accumulate,
) =>
    listReduceFromIndex(list, initial, 0, accumulate);

R listReduceFromIndex<T, R>(
  List<T> list,
  R initial,
  int index,
  R Function(R, T) accumulate,
) {
  if (index < 0) listGet(list, index);
  var result = initial;
  for (var i = index; i < list.length; i++) {
    result = accumulate(result, list[i]);
  }
  return result;
}

List<T> listSlice<T>(List<T> list, int begin, int end) {
  final from = begin.clamp(0, list.length);
  return List<T>.unmodifiable(
    list.getRange(from, end.clamp(from, list.length)),
  );
}

List<T> listSorted<T>(List<T> list, int Function(T, T) compare) =>
    List<T>.unmodifiable(_sorted<T>(list, compare));

/// A stable merge sort, as Dart's own sort isn't stable.
List<T> _sorted<T>(List<T> list, int Function(T, T) compare) {
  var from = List<T>.of(list);
  final length = from.length;
  // Runs of up to eight items, by insertion.
  const run = 8;
  for (var start = 0; start < length; start += run) {
    final end = start + run < length ? start + run : length;
    for (var i = start + 1; i < end; i++) {
      final item = from[i];
      var j = i;
      for (; j > start && compare(from[j - 1], item) > 0; j--) {
        from[j] = from[j - 1];
      }
      from[j] = item;
    }
  }
  if (length <= run) return from;
  var to = List<T>.of(from);
  for (var width = run; width < length; width *= 2) {
    for (var start = 0; start < length; start += 2 * width) {
      final middle = start + width < length ? start + width : length;
      final end = start + 2 * width < length ? start + 2 * width : length;
      var left = start;
      var right = middle;
      for (var i = start; i < end; i++) {
        final takeLeft = left < middle &&
            (right >= end || compare(from[left], from[right]) <= 0);
        to[i] = takeLeft ? from[left++] : from[right++];
      }
    }
    final swapped = from;
    from = to;
    to = swapped;
  }
  return from;
}

/// Sorts a builder, leaving it as it was where [compare] throws.
void listSort<T>(List<T> list, int Function(T, T) compare) {
  final length = list.length;
  final sorted = _sorted(list, compare);
  if (list.length != length) {
    panic('ListBuilder changed length during sort');
  }
  list.setAll(0, sorted);
}

void listAddAt<T>(List<T> list, T item, int at) {
  if (at < 0 || at > list.length) indexOutOfBounds(at, list.length);
  list.insert(at, item);
}

void listAddAll<T>(List<T> list, List<T> items, [int? at]) {
  if (at == null) {
    // Its own values, where they're the builder's, are copied first.
    list.addAll(identical(list, items) ? List<T>.of(items) : items);
  } else {
    if (at < 0 || at > list.length) indexOutOfBounds(at, list.length);
    list.insertAll(at, identical(list, items) ? List<T>.of(items) : items);
  }
}

T listRemoveLast<T>(List<T> list) =>
    list.isEmpty ? indexOutOfBounds(-1, 0) : list.removeLast();

void listReverse<T>(List<T> list) => list.setAll(0, List.of(list.reversed));

void listSet<T>(List<T> list, int index, T item) {
  if (index < 0 || index >= list.length) {
    indexOutOfBounds(index, list.length);
  }
  list[index] = item;
}

/// Replaces [removeCount] items from [index], by default all of them,
/// with [items], clamped to the builder's bounds, giving those removed.
List<T> listSplice<T>(
  List<T> list, [
  int? index,
  int? removeCount,
  List<T>? items,
]) {
  final from = (index ?? 0).clamp(0, list.length);
  final most = list.length - from;
  final end = from + (removeCount ?? most).clamp(0, most);
  final removed = List<T>.unmodifiable(list.getRange(from, end));
  final added = identical(list, items) ? List<T>.of(list) : items;
  list.replaceRange(from, end, added ?? const []);
  return removed;
}

// A Temper `Map` is a Dart `Map` that can't be changed, and a
// `MapBuilder` one that can, both in the order their keys were added.

Map<K, V> mapOf<K, V>(List<MapEntry<K, V>> entries) =>
    Map<K, V>.unmodifiable(Map<K, V>.fromEntries(entries));

V mapGet<K, V>(Map<K, V> map, K key) {
  final value = map[key];
  if (value == null && !map.containsKey(key)) throw MissingKey();
  return value as V;
}

V mapGetOr<K, V>(Map<K, V> map, K key, V fallback) {
  final value = map[key];
  return value == null && !map.containsKey(key) ? fallback : value as V;
}

V mapRemove<K, V>(Map<K, V> map, K key) {
  if (!map.containsKey(key)) throw MissingKey();
  return map.remove(key) as V;
}

List<K> mapKeys<K, V>(Map<K, V> map) => List<K>.unmodifiable(map.keys);

List<V> mapValues<K, V>(Map<K, V> map) => List<V>.unmodifiable(map.values);

List<MapEntry<K, V>> mapToList<K, V>(Map<K, V> map) =>
    List<MapEntry<K, V>>.unmodifiable(map.entries);

/// Walks a copy of the entries, so [action] may change the builder.
void mapForEach<K, V>(Map<K, V> map, void Function(K, V) action) {
  for (final MapEntry(:key, :value) in map.entries.toList(growable: false)) {
    action(key, value);
  }
}

List<T> mapToListWith<K, V, T>(Map<K, V> map, T Function(K, V) transform) {
  final mapped = <T>[];
  mapForEach(map, (key, value) => mapped.add(transform(key, value)));
  return List<T>.unmodifiable(mapped);
}

T queueRemoveFirst<T>(Queue<T> queue) =>
    queue.isEmpty ? indexOutOfBounds(0, 0) : queue.removeFirst();

/// A list literal's items, as a list that can't be changed.
List<T> listOf<T>(List<T> items) => List<T>.unmodifiable(items);

/// Whether two values are both null, or neither is and [equal] says so.
bool equalOrNull<T extends Object>(T? a, T? b, bool Function(T, T) equal) =>
    a == null || b == null ? identical(a, b) : equal(a, b);

/// A type as a value, `void` too, which Dart's own syntax can't name as
/// one.
Type typeOf<T>() => T;
