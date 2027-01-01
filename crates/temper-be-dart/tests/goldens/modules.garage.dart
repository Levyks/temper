// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'core.dart' as core;
import 'state.dart' as state2;

sealed class Engine {}

final class Diesel implements Engine {
  final int n;

  const Diesel(this.n);
}

String kind(Engine engine) {
  if (engine is Diesel) {
    return 'diesel ${engine.n}';
  } else {
    return 'other';
  }
}

String garage() {
  final parts = core.Ratio(1, 2);
  final state = state2.State(3);
  return '${kind(Diesel((state2.firstId + 1).toSigned(32)))} parts ${parts.d} state ${state.id}';
}

/// Does nothing: this module's top-level code only makes values.
void $init() {}
