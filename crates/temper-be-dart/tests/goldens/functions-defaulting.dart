// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

late int _fCalls;

int get fCalls {
  $init();
  return _fCalls;
}

set fCalls(int value) {
  $init();
  _fCalls = value;
}

int f() {
  fCalls = (fCalls + 1).toSigned(32);
  return 42;
}

int g([int? x]) {
  x ??= f();
  return x;
}

int? noInline() {
  print('noInline');
  return null;
}

final class Thing {
  void say([String? a, String? b]) {
    a ??= '';
    b ??= '';
    print('saying $a$b');
  }

  static void sayStatic(String a, [String? b]) {
    b ??= '';
    print('static $a$b');
  }
}

late int _inked;

int get inked {
  $init();
  return _inked;
}

set inked(int value) {
  $init();
  _inked = value;
}

final class StringHolder {
  final String string;

  const StringHolder(this.string);
}

String maybeEmpty(StringHolder? a) {
  inked = (inked + 1).toSigned(32);
  String? subject;
  bool? subject2;
  final String? subject3 = a == null ? null : a.string;
  subject2 = subject3 == null ? null : subject3.isEmpty;
  subject = subject2 == null ? null : '$subject2';
  if (subject == null) {
    return 'null';
  } else {
    return subject;
  }
}

int? maybeLength(String? a) {
  inked = (inked + 1).toSigned(32);
  if (a == null) {
    return null;
  } else {
    return temper.stringCountBetween(a, 0, a.length);
  }
}

int? maybeInc() {
  if (inked == 10) {
    return null;
  } else {
    inked = (inked + 1).toSigned(32);
    return inked;
  }
}

String chainMore(String? a) {
  int? subject1;
  final int? subject2 = maybeLength(a);
  subject1 = subject2 == null ? null : math.max<int>(subject2, 0);
  return '${subject1 == null ? -1 : subject1}';
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _fCalls = 0;
  print('fCalls=$_fCalls');
  print('g(   )=${g()}');
  print('fCalls=$_fCalls');
  print('g(123)=${g(123)}');
  print('fCalls=$_fCalls');
  print('g(null)=${g(noInline())}');
  print('fCalls=$_fCalls');
  Thing().say('hi');
  Thing().say(null, 'there');
  Thing().say('by', 'e');
  Thing.sayStatic('yall');
  _inked = 0;
  final int? subject4 = maybeInc();
  print('maybeInc() -> ${subject4 == null ? -1 : subject4}');
  print('inked: $_inked');
  print('lengthish "ab": ${chainMore('ab')}');
  print('lengthish null: ${chainMore(null)}');
  print('inked: $_inked');
  print('maybeEmpty "": ${maybeEmpty(StringHolder(''))}');
  print('maybeEmpty null: ${maybeEmpty(null)}');
  print('inked: $_inked');
}
