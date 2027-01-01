// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

String explicit(bool b) {
  if (b) {
    return 'true';
  }
  return 'false';
}

String halfAndHalf(bool b) {
  if (b) {
    return 'true';
  }
  return 'false';
}

String implicit(bool b) {
  if (b) {
    return 'true';
  } else {
    return 'false';
  }
}

String nested(bool a, bool b) {
  var result = 'neither';
  if (a) {
    if (b) {
      result = 'both';
    }
  } else {
    result = 'not a';
  }
  return result;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  var t = true;
  bool f = !t;
  print('explicit    true  -> ${explicit(t)}');
  print('explicit    false -> ${explicit(f)}');
  print('halfAndHalf true  -> ${halfAndHalf(t)}');
  print('halfAndHalf false -> ${halfAndHalf(f)}');
  print('implicit    true  -> ${implicit(t)}');
  print('implicit    false -> ${implicit(f)}');
  print('nested      true  false -> ${nested(t, f)}');
  print('nested      false true  -> ${nested(f, t)}');
}
