// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:collection' as collection;

import 'package:temper_core/temper_core.dart' as temper;

final class Thing {
  String get name => 'thing';
}

String describe(Object x) {
  if (x is Thing) {
    return x.name;
  }
  return 'other';
}

bool isThing(Object x) => x is Thing;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final bits = temper.BitVector(8);
  final List<int> ints = const <int>[1, 2];
  print(describe(Thing()));
  print(describe(MapEntry<String, int>('a', 1)));
  print(describe(bits));
  print(describe('s'));
  print(describe(1));
  print(describe(ints));
  print(
    describe(
      temper.mapOf<String, int>(
        temper.listOf(<MapEntry<String, int>>[MapEntry<String, int>('m', 2)]),
      ),
    ),
  );
  print(describe(<int>[]));
  print(describe(collection.Queue<int>()));
  print('${isThing(Thing())}');
  print('${isThing(bits)}');
}
