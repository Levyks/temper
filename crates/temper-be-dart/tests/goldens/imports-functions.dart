// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

import 'exporter.dart' as exporter;

double norm(double x, double y) {
  $init();
  return math.sqrt(exporter.normSquared(x, y));
}

double something(List<double> vals) {
  $init();
  return temper.listReduceFrom(vals, 0.0, exporter.normSquared);
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  var a = 3.0;
  double b = a + 1.0;
  final String values = temper.listJoin(
    temper.listOf(<double>[a, b, norm(a, b)]),
    ', ',
    (double it) => temper.float64ToString(it),
  );
  print('$values triangle');
  print(temper.float64ToString(something(temper.listOf(<double>[a, b]))));
}
