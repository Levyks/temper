// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

String show(String a, String b) {
  return '${temper.compareStrings(a, b)} ${temper.compareStrings(a, b) < 0} ${temper.compareStrings(a, b) <= 0} ${temper.compareStrings(a, b) > 0} ${temper.compareStrings(a, b) >= 0}';
}

int cmp(double a, double b) => a.compareTo(b);

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print(show('｡', '😀'));
  print(show('😀', '｡'));
  print(show('', '𐀀'));
  print(show('￿', '􏿿'));
  print(show('a｡b', 'a😀'));
  print(show('😀', '😁'));
  print(show('😀', '😀'));
  print(show('😀', '😀a'));
  print(show('', '😀'));
  print(show('', ''));
  print(show('z', 'a'));
  print(show('abc', 'abd'));
  print('${cmp(2.5, 1.0)} ${cmp(1.0, 2.5)} ${cmp(1.5, 1.5)}');
}
