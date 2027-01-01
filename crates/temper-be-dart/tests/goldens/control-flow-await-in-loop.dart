// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

late final temper.PromiseBuilder<String> _once;

temper.PromiseBuilder<String> get once {
  $init();
  return _once;
}

late final temper.PromiseBuilder<String> _later;

temper.PromiseBuilder<String> get later {
  $init();
  return _later;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _once = temper.PromiseBuilder<String>();
  _once.complete('same');
  _later = temper.PromiseBuilder<String>();
  temper.launch(() async {
    var i = 0;
    while (i < 2) {
      String s;
      try {
        s = await temper.settled(_once.promise);
      } on temper.BrokenPromise {
        s = '?';
      }
      print('$s $i');
      i = (i + 1).toSigned(32);
    }
    var j = 0;
    while (j < 2) {
      String s;
      try {
        s = await temper.settled(_later.promise);
      } on temper.BrokenPromise {
        s = '?';
      }
      print('$s $j');
      j = (j + 1).toSigned(32);
    }
    String t;
    try {
      t = await temper.settled(_once.promise);
    } on temper.BrokenPromise {
      t = '?';
    }
    print('$t after the loops');
  });
  _later.complete('later');
}
