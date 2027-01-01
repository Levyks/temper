// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import '_connected.dart' as connected;

sealed class OopsException extends temper.TemperException {}

final class Oops extends OopsException {
  @override
  String get message => 'oops';
}

/// Throws a [Oops].
int hostFails(int n) {
  $init();
  return connected.hostFails(n);
}

Future<int> hostBroken() {
  $init();
  return connected.hostBroken();
}

String caused(Exception e) {
  String? subject;
  final Exception? subject2 = temper.errorCause(e);
  subject = subject2 == null ? null : temper.errorMessage(subject2);
  if (subject == null) {
    return 'nothing';
  } else {
    return subject;
  }
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('before');
  temper.launch(() async {
    final Future<int> p = hostBroken();
    int first;
    try {
      first = await temper.settled(p);
    } on temper.BrokenPromise catch (e) {
      print('first caused by ${caused(e)}');
      first = -1;
    }
    int again;
    try {
      again = await temper.settled(p);
    } on temper.BrokenPromise catch (e2) {
      print('again caused by ${caused(e2)}');
      again = -2;
    }
    print('after $first $again');
    final ours = temper.PromiseBuilder<int>();
    ours.breakPromise();
    int o;
    try {
      o = await temper.settled(ours.promise);
    } on temper.BrokenPromise catch (e3) {
      print('ours caused by ${caused(e3)}');
      o = -3;
    }
    print('after $o');
    int m;
    try {
      m = hostFails(1);
    } on Oops {
      m = -4;
    }
    print('after $m');
  });
}
