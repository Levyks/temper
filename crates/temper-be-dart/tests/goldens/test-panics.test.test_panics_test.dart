// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

sealed class Problem extends temper.TemperException {}

final class Oops extends Problem {
  @override
  String get message => 'oops';
}

/// Throws a [Oops].
int at(List<int> ls, int i) {
  if (i == 99) {
    throw Oops();
  }
  return temper.listGet(ls, i);
}

void main() {
  unit.test('passes before', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int actual = (1 + 1).toSigned(32);
      final expected = 2;
      test.assert_(
        actual == expected,
        () => 'expected 1 + 1 == ($expected) not ($actual)',
      );
    });
  });
  unit.test('panics reading past the end', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int n;
      try {
        n = at(const <int>[1, 2], 5);
      } on Oops {
        n = -1;
      }
      final int actual = n;
      final expected = -1;
      test.assert_(
        actual == expected,
        () => 'expected n == ($expected) not ($actual)',
      );
    });
  });
  unit.test('dies outright', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      temper.panic();
    });
  });
  unit.test('fails an assertion', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_((1 + 1).toSigned(32) == 3, () => 'wrong on purpose');
    });
  });
  unit.test('passes after', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int actual = at(const <int>[1, 2], 1);
      final expected = 2;
      test.assert_(
        actual == expected,
        () => 'expected at([1, 2], 1) == ($expected) not ($actual)',
      );
    });
  });
  unit.test('dies after failing', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_((1 + 1).toSigned(32) == 3, () => 'failed before');
      temper.panic();
    });
  });
}
