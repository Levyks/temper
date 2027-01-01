// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:host_error_tests/src/host_error_tests.dart' as hostErrorTests;
import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

int specific(int Function() f) {
  try {
    return f();
  } on hostErrorTests.Oops {
    return -1;
  }
}

/// Throws a [temper.ParseException].
int parsed(String text) {
  final int n = temper.stringToInt32(text);
  int h;
  try {
    h = hostErrorTests.hostFails(1);
  } on hostErrorTests.Oops catch (failure) {
    temper.panic('panic', failure);
  }
  return (n + h).toSigned(32);
}

/// Throws a [hostErrorTests.Oops].
int checked(int n) {
  if (n > 1) {
    throw hostErrorTests.Oops();
  }
  return n;
}

String counted(List<String> texts) {
  List<int> counts;
  try {
    counts =
        temper.listMap(texts, (String t) => checked(temper.stringToInt32(t)));
  } on Exception catch (e1) {
    if (e1 is! hostErrorTests.OopsException && e1 is! temper.CoreException) {
      rethrow;
    }
    counts = const <int>[];
  }
  return '[${temper.listJoin(counts, ',', (int n) => '$n')}]';
}

temper.Generator<int> generated(temper.Generator<int> Function() make) =>
    make();

temper.Generator<int> steps(bool host) {
  return generated(
    () => temper.Generator<int>(() sync* {
      try {
        try {
          yield 0;
          if (host) {
            hostErrorTests.hostFails(1);
          }
        } on hostErrorTests.Oops {
          yield -1;
        }
        throw hostErrorTests.Oops();
      } on hostErrorTests.Oops catch (caught) {
        throw temper.withCause(temper.BrokenGenerator(), caught);
      }
    }),
  );
}

String stepped(temper.Generator<int> g) {
  try {
    g.next();
  } on temper.BrokenGenerator {
  }
  var failed = false;
  temper.BrokenGenerator? caught = null;
  try {
    g.next();
  } on temper.BrokenGenerator catch (failure) {
    caught = failure;
    failed = true;
  }
  if (failed) {
    final temper.BrokenGenerator e = caught!;
    final string = '${temper.errorMessage(e)}, caused by an Oops: ';
    final Exception? it = temper.errorCause(e);
    return '$string${it != null && it is hostErrorTests.Oops}';
  }
  return 'no error';
}

void main() {
  unit.test('host errors are panics', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(
        () {
          int r;
          try {
            r = hostErrorTests.hostFails(1);
          } on hostErrorTests.Oops {
            r = -1;
          }
          test.assert_(r != -1, () => 'expected r != -1');
        },
        'host error 1',
      );
      test.assertPanics(
        () {
          int r;
          try {
            r = hostErrorTests.hostFails(2);
          } on hostErrorTests.Oops {
            r = -1;
          }
          test.assert_(r != -1, () => 'expected r != -1');
        },
        'host error 2',
      );
      test.assertPanics(
        () {
          int r;
          try {
            r = hostErrorTests.hostFails(3);
          } on hostErrorTests.Oops {
            r = -1;
          }
          test.assert_(r != -1, () => 'expected r != -1');
        },
        'host error 3',
      );
    });
  });
  unit.test('host test failure is no panic', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assertPanics(() => hostErrorTests.hostFailsTest());
    });
  });
  unit.test('declared type handler', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final int h = specific(() => hostErrorTests.hostFails(1));
      test.assert_(h != -1, () => 'caught');
    });
  });
  unit.test('parse error handler', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int v;
      try {
        v = parsed('1');
      } on temper.ParseException {
        v = -1;
      }
      test.assert_(v != -1, () => 'caught');
    });
  });
  unit.test('several libraries handler', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      int j;
      try {
        j = (temper.stringToInt32('2') + hostErrorTests.hostFails(1)).toSigned(32);
      } on Exception catch (e) {
        if (e is! temper.CoreException && e is! hostErrorTests.OopsException) {
          rethrow;
        }
        print('caught ${temper.errorMessage(e)}');
        j = -1;
      }
      test.assert_(j != -1, () => 'caught');
    });
  });
  unit.test('generic call handler', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final all = '${counted(const <String>['0', '1'])} ${counted(const <String>['0', 'x'])} ${counted(const <String>['0', '9'])}';
      test.assert_(all == '[0,1] [] []', () => all);
      List<int> h;
      try {
        h = temper.listMap(
          const <String>['0'],
          (String t) => (temper.stringToInt32(t) + hostErrorTests.hostFails(1)).toSigned(32),
        );
      } on Exception catch (e2) {
        if (e2 is! hostErrorTests.OopsException && e2 is! temper.CoreException) {
          rethrow;
        }
        h = const <int>[-1];
      }
      test.assert_(temper.listGet(h, 0) != -1, () => 'caught');
    });
  });
  unit.test('generator step', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final String ours = stepped(steps(false));
      final want = 'broken generator, caused by an Oops: true';
      test.assert_(ours == want, () => ours);
      final String theirs = stepped(steps(true));
      test.assert_(theirs == '', () => 'caught: $theirs');
    });
  });
}
