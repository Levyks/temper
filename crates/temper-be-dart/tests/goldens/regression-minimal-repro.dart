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
  final List<int> ls = const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
  print('All  ${temper.listJoin(ls, ', ', (int x) => '$x')}');
  print(
    'Even ${temper.listJoin(temper.listFilter(ls, (int x) => x & 1 == 0), ', ', (int x) => '$x')}',
  );
  print(
    'Odd  ${temper.listJoin(temper.listFilter(ls, (int x) => x & 1 != 0), ', ', (int x) => '$x')}',
  );
  print(
    'Neg  ${temper.listJoin(temper.listMap(ls, (int x) => (-x).toSigned(32)), ', ', (int x) => '$x')}',
  );
  final List<String> strs = temper.stringSplit('1 ; 2 ; 3', ' ; ');
  print('Splt ${temper.listJoin(strs, ', ', (String x) => x)}');
}
