// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

int helper() => 1;

int shadowed() {
  var t = 0;
  final helper2 = 5;
  t = (t + helper2).toSigned(32);
  return (t + helper()).toSigned(32);
}

String redeclared() {
  var s = '';
  {
    final x = 1;
    s = '$s${(x + 1).toSigned(32)}';
  }
  {
    final x = 'a';
    s = '$s${x}b';
  }
  return s;
}

int chain(int n) {
  int d;
  if (n == 0) {
    d = 10;
  } else if (n == 1) {
    d = 11;
  } else {
    d = 12;
  }
  return (d + n).toSigned(32);
}

int again(int n) {
  int d;
  if (n > 0) {
    d = n;
  } else {
    d = (-n).toSigned(32);
  }
  d = (d + 1).toSigned(32);
  return d;
}

int partial(int n) {
  var total = 0;
  int d;
  if (n > 0) {
    d = n;
    total = (total + d).toSigned(32);
  } else {
    print('none');
  }
  return total;
}

int unset(int n) {
  int d;
  if (n > 0) {
    d = temper.int32Mul(n, 2);
  } else {
    print('unset');
  }
  return n;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('shadowed ${shadowed()}');
  print('redeclared ${redeclared()}');
  print('chain ${chain(0)} ${chain(1)} ${chain(2)}');
  print('again ${again(2)} ${again(-3)}');
  print('partial ${partial(2)} ${partial(0)}');
  print('unset ${unset(3)} ${unset(0)}');
}
