// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_std/regex.dart' as regex;

int wheels() => 4;

final class Wheel {
  int spokes() => (wheels() + regex.oneOrMore(regex.Dot).min).toSigned(32);
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
