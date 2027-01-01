// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  var nci = 1;
  print('nci = $nci');
  nci = 2;
  print('nci = $nci');
  int nc;
  nc = 1;
  print('nc = $nc');
  nc = 2;
  print('nc = $nc');
  var i = 0;
  while (i < 3) {
    int ncl;
    ncl = i;
    print('ncl = $ncl');
    i = (i + 1).toSigned(32);
  }
  final ci = 1;
  print('ci = $ci');
  print('failed to set ci');
  print('ci = $ci');
  int c;
  c = 1;
  print('c = $c');
  print('failed to set c');
  print('c = $c');
  var i2 = 0;
  while (i2 < 3) {
    int cl;
    cl = i2;
    print('cl = $cl');
    i2 = (i2 + 1).toSigned(32);
  }
}
