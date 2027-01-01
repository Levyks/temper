// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

final class C {
  late final int backed;

  C([int? backed]) {
    if (backed == null) {
      print('initializing backed');
      backed = 1;
    }
    this.backed = backed;
  }

  int get computed {
    print('computing computed');
    return 1;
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
  print('about to create instance');
  final c = C();
  print('about to get backed');
  print('c.backed=${c.backed}');
  print('about to get computed');
  print('c.computed=${c.computed}');
  print('done');
}
