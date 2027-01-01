// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:collection' as collection;

import 'package:temper_core/temper_core.dart' as temper;

late final collection.Queue<String> _queue;

collection.Queue<String> get queue {
  $init();
  return _queue;
}

void checkEmpty() {
  print(queue.isEmpty ? 'Empty' : 'Not empty');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _queue = collection.Queue<String>();
  checkEmpty();
  if (!_queue.isEmpty) {
    print(temper.queueRemoveFirst(_queue));
  }
  _queue.add('foo');
  _queue.add('bar');
  print(temper.queueRemoveFirst(_queue));
  _queue.add('baz');
  print(temper.queueRemoveFirst(_queue));
  _queue.add('boo');
  checkEmpty();
  while (!_queue.isEmpty) {
    print(temper.queueRemoveFirst(_queue));
  }
  checkEmpty();
  final numbers = collection.Queue<int?>();
  var sum = 0;
  var i = 0;
  while (i < 100) {
    numbers.add(i);
    numbers.add(null);
    if (i.remainder(3) == 0) {
      final int int32 = sum;
      final int? subject = temper.queueRemoveFirst(numbers);
      sum = (int32 + (subject == null ? -1000 : subject)).toSigned(32);
      final int value = sum;
      final int? subject2 = temper.queueRemoveFirst(numbers);
      sum = (value + (subject2 == null ? 1 : subject2)).toSigned(32);
    }
    i = (i + 1).toSigned(32);
  }
  var order = true;
  var expected = 34;
  while (!numbers.isEmpty) {
    final int? n = temper.queueRemoveFirst(numbers);
    if (n != null) {
      if (n != expected) {
        order = false;
      }
      expected = (expected + 1).toSigned(32);
    }
  }
  print('sum $sum, in order $order, through $expected');
}
