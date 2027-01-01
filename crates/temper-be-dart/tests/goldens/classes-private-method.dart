// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

final class C {
  int _helper(int x) => (x + 1).toSigned(32);

  int method1(int x) => _helper(temper.int32Mul(x, 2));

  int method2(int x) => _helper(temper.int32Mul(x, 3));
}

final class Money {
  final int _cents;
  int _spent;

  Money(int cents)
      : _cents = cents,
        _spent = 0;

  int _whole() => (_cents ~/ 100).toSigned(32);

  int get _rounded => ((_cents + 50).toSigned(32) ~/ 100).toSigned(32);

  Money plus(Money other) => Money((_cents + other._cents).toSigned(32));

  bool sameWhole(Money other) => _whole() == other._whole();

  bool sameRounded(Money other) => _rounded == other._rounded;

  void spendFrom(Money other) {
    other._spent = (other._spent + 1).toSigned(32);
  }

  int get timesSpent => _spent;

  @override
  String toString() => '$_cents cents';
}

abstract mixin class Sink {
  int end();
}

final class TenSink implements Sink {
  @override
  int end() => 10;
}

final class Note {
  final String body;

  const Note(this.body);

  Note text(String more) => Note('$body$more');
}

final class Label {
  final int _end;

  const Label(int end) : _end = end;

  String get text => 'label';

  int close(Sink sink) => (sink.end() + _end).toSigned(32);

  String noted(String more) => Note(text).text(more).body;
}

final class Tally {
  final int depth;
  late final int _size;

  Tally(int size, Tally? parent, List<Tally> children)
      : depth = parent == null ? 0 : (parent.depth + 1).toSigned(32) {
    int sum = size;
    var i = 0;
    while (i < children.length) {
      sum = (sum + temper.listGet(children, i)._size).toSigned(32);
      i = (i + 1).toSigned(32);
    }
    _size = (sum + depth).toSigned(32);
  }

  int get total => _size;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final c = C();
  print('method1(10)=${c.method1(10)}');
  print('method2(10)=${c.method2(10)}');
  final a = Money(150);
  final b = Money(175);
  print('plus: ${a.plus(b).toString()}');
  print('same whole: ${a.sameWhole(b)}');
  print('same rounded: ${a.sameRounded(b)}');
  a.spendFrom(b);
  a.spendFrom(b);
  print('b spent: ${b.timesSpent}');
  final label = Label(1);
  print('close: ${label.close(TenSink())}');
  print('noted: ${label.noted('!')}');
  final leaf = Tally(2, null, const <Tally>[]);
  final mid = Tally(3, leaf, temper.listOf(<Tally>[leaf, leaf]));
  final top = Tally(1, mid, temper.listOf(<Tally>[mid, leaf]));
  print('depths: ${leaf.depth} ${mid.depth} ${top.depth}');
  print('totals: ${leaf.total} ${mid.total} ${top.total}');
}
