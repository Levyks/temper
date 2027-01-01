// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  final v = temper.BitVector(16);
  print('v[2]=${v[2]}');
  print('v[3]=${v[3]}');
  print('v[3] <- true');
  v[3] = true;
  print('v[2]=${v[2]}');
  print('v[3]=${v[3]}');
  print('v[3] <- false');
  v[3] = false;
  print('v[2]=${v[2]}');
  print('v[3]=${v[3]}');
  v[100] = true;
  v[200] = false;
  print(
    'v[99]=${v[99]} v[100]=${v[100]} v[101]=${v[101]} v[200]=${v[200]} v[-1]=${v[-1]}',
  );
  v[1000] = true;
  print('v[999]=${v[999]} v[1000]=${v[1000]} v[100]=${v[100]}');
  final u = temper.BitVector(0);
  u[8] = true;
  u[32] = true;
  u[64] = true;
  print(
    '${u[7]} ${u[8]} ${u[9]} ${u[31]} ${u[32]} ${u[33]} ${u[63]} ${u[64]} ${u[65]}',
  );
  v[1000] = false;
  print('v[1000]=${v[1000]} v[999]=${v[999]}');
  final w = temper.BitVector(-9);
  w[1] = true;
  print('w[0]=${w[0]} w[1]=${w[1]}');
  print('before');
  v[-1] = true;
  print('not reached');
}
