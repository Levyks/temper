// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:core' as core2;
import 'dart:core';

import 'package:temper_core/temper_core.dart' as temper;

core2.String greet(core2.String who) => 'hello from $who';

int share(int n, int d) {
  if (d == 0) {
    return 0;
  } else {
    return temper.int32Div(n, d);
  }
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
