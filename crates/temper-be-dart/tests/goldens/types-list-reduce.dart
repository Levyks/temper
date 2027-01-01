// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

bool all<T>(List<T> items, bool Function(T item) check) {
  return temper.listReduceFrom(items, true, (bool result, T it) {
    if (result) {
      return check(it);
    } else {
      return false;
    }
  });
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final List<int> vals = const <int>[2, 3, 4];
  final int sum =
      temper.listReduce(vals, (int sum, int n) => (sum + n).toSigned(32));
  final String poorReverseJoin =
      temper.listReduceFrom(vals, '', (String text, int n) => '$n$text');
  print('Reductions: $sum $poorReverseJoin');
  print('All even: ${all<int>(vals, (int n) => n.remainder(2) == 0)}');
  print('All positive: ${all<int>(vals, (int n) => n > 0)}');
}
