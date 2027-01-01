// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

int fib(int i) {
  var a = 0;
  var b = 1;
  while (i > 0) {
    final int c = (a + b).toSigned(32);
    a = b;
    b = c;
    i = (i - 1).toSigned(32);
  }
  return a;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  var zero = 0;
  print('fib(1)=${fib((zero + 1).toSigned(32))}');
  print('fib(10)=${fib((zero + 10).toSigned(32))}');
  print('fib(20)=${fib((zero + 20).toSigned(32))}');
}
