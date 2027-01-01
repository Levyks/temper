// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import '_connected.dart' as connected;

sealed class OopsException extends temper.TemperException {}

final class Oops extends OopsException {
  @override
  String get message => 'oops';
}

/// Throws a [Oops].
int hostFails(int n) => connected.hostFails(n);

void hostFailsTest() {
  connected.hostFailsTest();
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
