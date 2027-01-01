// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;
import 'package:temper_std/testing.dart' as testing;
import 'package:test/test.dart' as unit;

Future<int> soon(int n) {
  final pb = temper.PromiseBuilder<int>();
  temper.launch(() async {
    pb.complete(n);
  });
  return pb.promise;
}

Future<int> broken() {
  final pb = temper.PromiseBuilder<int>();
  pb.breakPromise();
  return pb.promise;
}

sealed class PortException extends temper.TemperException {}

final class PortClosed extends PortException {
  final int port;

  PortClosed(this.port);

  @override
  String get message => 'port closed (port: $port)';
}

/// Throws a [PortClosed].
int open(int port) {
  throw PortClosed(port);
}

void main() {
  unit.test('fails in an async block', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      temper.launch(() async {
        test.assert_((1 + 1).toSigned(32) == 3, () => 'failed in async');
      });
    });
  });
  unit.test('passes in an async block', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      temper.launch(() async {
        test.assert_((1 + 1).toSigned(32) == 2, () => 'not shown');
      });
    });
  });
  unit.test('fails in a later turn', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final pb = temper.PromiseBuilder<int>();
      temper.launch(() async {
        int n;
        try {
          n = await temper.settled(pb.promise);
        } on temper.BrokenPromise {
          n = -1;
        }
        test.assert_(n == 2, () => 'later turn got $n');
      });
      temper.launch(() async {
        pb.complete(1);
      });
    });
  });
  unit.test('passes after a later turn', () {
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
  unit.test('fails hard in an async block', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      temper.launch(() async {
        test.fail('failed hard in async');
      });
    });
  });
  unit.test('dies in an async block', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      temper.launch(() async {
        temper.panic();
      });
    });
  });
  unit.test('passes after', () {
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
  unit.test('waits on nothing', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final never = temper.PromiseBuilder<int>();
      temper.launch(() async {
        int n;
        try {
          n = await temper.settled(never.promise);
        } on temper.BrokenPromise {
          n = -1;
        }
        test.assert_(false, () => 'ran $n');
      });
    });
  });
  unit.test('own failure wins', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      test.assert_(false, () => 'soft failure');
      temper.launch(() async {
        test.fail('async failure');
      });
      final List<int> ls = const <int>[1];
      final int actual = temper.listGet(ls, 5);
      final expected = 1;
      test.assert_(
        actual == expected,
        () => 'expected ls[5] == ($expected) not ($actual)',
      );
    });
  });
  unit.test('awaits', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        try {
          final int n = await temper.settled(soon(1));
          {
            final int actual = n;
            final expected = 1;
            test.assert_(
              actual == expected,
              () => 'expected n == ($expected) not ($actual)',
            );
          }
          if (await temper.settled(soon(n)) == 1) {
            final int actual = await temper.settled(soon(2));
            final expected = 2;
            test.assert_(
              actual == expected,
              () => 'expected await soon(2) == ($expected) not ($actual)',
            );
          } else {
            test.assert_(false, () => 'expected false');
          }
          int r;
          try {
            r = await temper.settled(broken());
          } on temper.BrokenPromise {
            r = 5;
          }
          {
            final int actual = r;
            final expected = 5;
            test.assert_(
              actual == expected,
              () => 'expected r == ($expected) not ($actual)',
            );
          }
          t.endAwaiting(null);
        } on temper.BrokenPromise catch (e) {
          t.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
  unit.test('returns after an await', () {
    final t = testing.Test();
    return temper.runTest(t.softFailToHard, () {
      final testing.Test t2 = t;
      t2.beginAwaiting();
      temper.launch(() async {
        try {
          if (await temper.settled(soon(1)) == 1) {
            t2.endAwaiting(null);
            return;
          }
          t.assert_(false, () => 'unreached');
          t2.endAwaiting(null);
        } on temper.BrokenPromise catch (e) {
          t2.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
  unit.test('returns in a handler', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        int n;
        int? held = null;
        try {
          held = await temper.settled(soon(1));
        } on temper.BrokenPromise {
        }
        if (held == null) {
          t.endAwaiting(null);
          return;
        } else {
          n = held;
        }
        int m;
        int? held2 = null;
        try {
          held2 = await temper.settled(broken());
        } on temper.BrokenPromise {
        }
        if (held2 == null) {
          t.endAwaiting(null);
          return;
        } else {
          m = held2;
        }
        test.assert_(false, () => 'went on $n $m');
        t.endAwaiting(null);
      });
    });
  });
  unit.test('awaits in a loop', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        var sum = 0;
        var i = 0;
        while (i < 4) {
          if (i == 1) {
            i = (i + 1).toSigned(32);
            continue;
          }
          if (i == 3) {
            break;
          }
          int k;
          try {
            k = await temper.settled(soon(i));
          } on temper.BrokenPromise {
            k = -1;
          }
          {
            final int actual = k;
            final int expected = i;
            test.assert_(
              actual == expected,
              () => 'expected k == ($expected) not ($actual)',
            );
          }
          sum = (sum + k).toSigned(32);
          i = (i + 1).toSigned(32);
        }
        {
          final int actual = sum;
          final expected = 2;
          test.assert_(
            actual == expected,
            () => 'expected sum == ($expected) not ($actual)',
          );
        }
        t.endAwaiting(null);
      });
    });
  });
  unit.test('fails after an await', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        try {
          final int n = await temper.settled(soon(1));
          test.assert_(n == 2, () => 'own await got $n');
          t.endAwaiting(null);
        } on temper.BrokenPromise catch (e) {
          t.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
  unit.test('fails hard after an await', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        try {
          final int n = await temper.settled(soon(1));
          test.assertHard(n == 2, () => 'own hard got $n');
          test.assert_(false, () => 'went on');
          t.endAwaiting(null);
        } on temper.BrokenPromise catch (e) {
          t.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
  unit.test('awaits a broken promise', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        try {
          await temper.settled(broken());
          test.assert_(false, () => 'went on');
          t.endAwaiting(null);
        } on temper.BrokenPromise catch (e) {
          t.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
  unit.test('throws after an await', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        try {
          final int n = await temper.settled(soon(1));
          open(n);
          test.assert_(false, () => 'went on');
          t.endAwaiting(null);
        } on Exception catch (e) {
          if (e is! temper.CoreException && e is! PortException) {
            rethrow;
          }
          t.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
  unit.test('never ends', () {
    final test = testing.Test();
    return temper.runTest(test.softFailToHard, () {
      final testing.Test t = test;
      t.beginAwaiting();
      temper.launch(() async {
        try {
          await temper.settled(temper.PromiseBuilder<int>().promise);
          test.assert_(false, () => 'went on');
          t.endAwaiting(null);
        } on temper.BrokenPromise catch (e) {
          t.endAwaiting(temper.errorMessage(e));
        }
      });
    });
  });
}
