// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

sealed class Problem extends temper.TemperException {}

final class Oops extends Problem {
  @override
  String get message => 'oops';
}

typedef Attempt = void Function();

bool tries(Attempt f) {
  var finished = true;
  try {
    f();
  } on Oops {
    finished = false;
  }
  return finished;
}

int? find(String key) {
  if (key == 'one') {
    return 1;
  } else {
    return null;
  }
}

void main() {
  unit.test('passes before', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_(
        tries(() {
          final int? actual = find('one');
          final expected = 1;
          test.assert_(
            actual == expected,
            () => 'expected find("one") == ($expected) not (${actual == null ? 'null' : '$actual'})',
          );
        }),
        () => 'expected tries { assert(find("one") == 1); }',
      );
    });
  });
  unit.test('fails past an orelse', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      tries(() => test.fail('failed on purpose'));
      test.fail('swallowed');
    });
  });
  unit.test('narrows after fail', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int? n = find('one');
      if (n == null) {
        test.fail('one not found');
      }
      final int actual = (n! + 1).toSigned(32);
      final expected = 2;
      test.assert_(
        actual == expected,
        () => 'expected n + 1 == ($expected) not ($actual)',
      );
    });
  });
  unit.test('fails before narrowing', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int? n = find('two');
      if (n == null) {
        test.fail('two not found');
      }
      test.assert_((n! + 1).toSigned(32) == 3, () => 'went on');
    });
  });
  unit.test('collects soft failures', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_((1 + 1).toSigned(32) == 3, () => 'first');
      test.assert_(true, () => 'not shown');
      test.assert_((2 + 2).toSigned(32) == 5, () => 'second');
    });
  });
  unit.test('fails hard after soft failures', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_(false, () => 'soft before');
      test.fail('then hard');
    });
  });
  unit.test('fails a hard assertion past an orelse', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      tries(
        () => test.assertHard(
          (1 + 1).toSigned(32) == 3,
          () => 'hard assertion',
        ),
      );
      test.fail('swallowed');
    });
  });
  unit.test('hardens soft failures past an orelse', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_(false, () => 'soft only');
      tries(() => test.softFailToHard());
      test.fail('swallowed');
    });
  });
  unit.test('passes after', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int? actual = find('one');
      final expected = 1;
      test.assert_(
        actual == expected,
        () => 'expected find("one") == ($expected) not (${actual == null ? 'null' : '$actual'})',
      );
    });
  });
}
