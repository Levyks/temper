// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

void sayHello(String _3cc_3bd_3bf_3bc_3b1) {
  print('Hello, $_3cc_3bd_3bf_3bc_3b1!');
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  sayHello('World');
}
