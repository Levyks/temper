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

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('before');
  int k;
  try {
    k = positive(1);
  } on NotPositive {
    k = 0;
  }
  if (k > 0) {
    temper.panic();
  } else {
    try {
      positive(-1);
    } on NotPositive catch (failure) {
      temper.panic('panic', failure);
    }
    temper.panic();
  }
}
