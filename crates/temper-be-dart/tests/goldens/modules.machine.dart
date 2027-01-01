// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_std/regex.dart' as regex2;

import 'parts/regex.dart' as regex;
import 'state.dart' as state2;

String describe() {
  final state = state2.State(state2.firstId);
  final engine = state2.Engine(regex.wheels());
  final int least = regex2.oneOrMore(regex2.Dot).min;
  final parts = state2.Parts((engine.n + least).toSigned(32));
  return 'state ${state.id} engine ${engine.n} parts ${parts.count}';
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
