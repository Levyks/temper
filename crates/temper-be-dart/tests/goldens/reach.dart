// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

late int _shownCount;

int get shownCount {
  $init();
  return _shownCount;
}

set shownCount(int value) {
  $init();
  _shownCount = value;
}

const int base = 1;
late final int _checked;

int get checked {
  $init();
  return _checked;
}

int shown(int n) {
  $init();
  shownCount = (shownCount + 1).toSigned(32);
  return (n + base).toSigned(32);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  _shownCount = 0;
  _checked = shown(2);
  print('shown ${shown(1)}');
}
