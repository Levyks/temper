// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int share(int n, int d) => temper.int32Div(n, d);

final class Ratio {
  final int n;
  final int d;

  const Ratio(this.n, this.d);

  bool eq(Ratio other) =>
      temper.int32Mul(n, other.d) == temper.int32Mul(other.n, d);
}

Ratio? ratioOf(int n, int d) {
  if (d == 0) {
    return null;
  } else {
    return Ratio(n, d);
  }
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
