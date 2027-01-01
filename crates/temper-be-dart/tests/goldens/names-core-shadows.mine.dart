// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class String {
  final int text;

  const String(this.text);

  int get doubled => temper.int32Mul(text, 2);
}

final class List {
  final int n;

  const List(this.n);
}

int ignore(int x) => (x + 1).toSigned(32);

const int Boolean = 7;

int summary() {
  final s = String(3);
  final l = List(4);
  return ((((s.text + s.doubled).toSigned(32) + l.n).toSigned(32) + ignore(10)).toSigned(32) +
      Boolean).toSigned(32);
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
