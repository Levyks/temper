// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

void f(temper.Generator<temper.Empty> Function() body) {
  final temper.Generator<temper.Empty> generator = body();
  print('f0');
  generator.next();
  print('f1');
  generator.next();
  print('f2');
  generator.next();
  print('f3');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  f(
    () => temper.Generator<temper.Empty>(() sync* {
      var i = 0;
      while (true) {
        print('generated $i');
        i = (i + 1).toSigned(32);
        yield temper.empty;
      }
    }),
  );
}
