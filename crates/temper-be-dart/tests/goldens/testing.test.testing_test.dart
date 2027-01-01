// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing2;
import 'package:test/test.dart' as unit;
import 'package:testing/src/testing.dart' as testing;

int runs = 0;
const int base = 10;
bool _started2 = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started2) {
    return;
  }
  _started2 = true;
  testing.$init();
}

void main() {
  unit.test('twice works', () {
    $init();
    final test = testing2.Test();
    return temper.runTest(test.softFailToHard, () {
      final int x = testing.twice(2);
      runs = ((runs + x).toSigned(32) + base).toSigned(32);
    });
  });
  unit.test('names: punctuation, \'quotes\', and ünïcode', () {
    $init();
    final t = testing2.Test();
    return temper.runTest(t.softFailToHard, () {
      testing.twice(runs);
      final testing.Step step = testing.twice;
      runs = testing.stepped(step, runs);
    });
  });
  unit.test('locals a test assigns', () {
    $init();
    final test = testing2.Test();
    return temper.runTest(test.softFailToHard, () {
      var n = 0;
      var i = 0;
      while (i < 3) {
        n = (n + testing.twice(i)).toSigned(32);
        i = (i + 1).toSigned(32);
      }
      runs = n;
    });
  });
}
