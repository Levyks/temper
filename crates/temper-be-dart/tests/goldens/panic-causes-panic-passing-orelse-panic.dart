// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class Problem extends temper.TemperException {}

final class NotPositive extends Problem {
  final int n;

  NotPositive(this.n);

  @override
  String get message => 'not positive (n: $n)';
}

/// Throws a [NotPositive].
int positive(int n) {
  if (n <= 0) {
    throw NotPositive(n);
  }
  return n;
}

/// Throws a [NotPositive].
int read(List<int> ls, int i) {
  positive((i + 1).toSigned(32));
  return temper.listGet(ls, i);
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
  int r;
  try {
    r = read(const <int>[1, 2], 5);
  } on NotPositive catch (failure) {
    temper.panic('panic', failure);
  }
  print('after $r');
}
