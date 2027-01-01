// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

abstract mixin class AlphaInterface {}

final class BravoClass implements AlphaInterface {}

final class CharlieClass implements AlphaInterface {}

void checkB(AlphaInterface instance) {
  print(instance is BravoClass ? 'yep' : 'nope');
}

void checkIfB(AlphaInterface instance) {
  print(instance is BravoClass ? 'yep' : 'nope');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  checkB(BravoClass());
  checkB(CharlieClass());
  final List<AlphaInterface> items =
      temper.listOf(<AlphaInterface>[BravoClass(), CharlieClass()]);
  checkB(temper.listGet(items, 0));
  checkB(temper.listGet(items, 1));
  checkIfB(temper.listGet(items, 0));
  checkIfB(temper.listGet(items, 1));
}
