// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int good(int x) {
  $init();
  return (x + 1).toSigned(32);
}

int mismatched(int x) {
  temper.panic();
}

int misspelled(String s) {
  temper.panic();
}

int unknownType(Object x) => 1;

int afterUnclosed(int x) => temper.int32Mul(x, 3);

String stored(int x) {
  temper.panic();
}

int returned() {
  temper.panic();
}

final class Box {
  final int value;

  const Box(this.value);

  int get() => value;

  String bad() {
    temper.panic();
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final box = Box(3);
  print('${good(1)} ${unknownType(1)} ${afterUnclosed(2)} ${box.get()}');
  print(
    '${mismatched(1)} ${stored(1)} ${returned()} ${temper.panic()} ${box.bad()}',
  );
  misspelled('a');
  print('after');
}
