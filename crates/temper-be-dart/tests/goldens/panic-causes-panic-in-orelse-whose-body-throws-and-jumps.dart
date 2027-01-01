// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class Problem extends temper.TemperException {}

final class NotPositive extends Problem {
  final int n;

  NotPositive(this.n);

  @override
  String get message => 'not positive (n: $n)';
}

int noisy(int n) {
  print('made $n');
  return n;
}

int first(List<int> ns) {
  var found = 0;
  var i = 0;
  while (i < ns.length) {
    final int n = temper.listGet(ns, i);
    try {
      if (n <= 0) {
        throw NotPositive(noisy(n));
      }
      if (found > 0) {
        break;
      }
      found = n;
    } on NotPositive catch (failure) {
      temper.panic('panic', failure);
    }
    i = (i + 1).toSigned(32);
  }
  return found;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('before');
  print('after ${first(const <int>[1, -2])}');
}
