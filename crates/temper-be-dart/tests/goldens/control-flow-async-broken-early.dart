// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

late final temper.PromiseBuilder<int> _b;

temper.PromiseBuilder<int> get b {
  $init();
  return _b;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _b = temper.PromiseBuilder<int>();
  temper.launch(() async {
    int v;
    try {
      v = await temper.settled(_b.promise);
    } on temper.BrokenPromise {
      v = -1;
    }
    print('got $v');
  });
  _b.breakPromise();
}
