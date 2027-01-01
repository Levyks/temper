// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'dart:math' as math;

import 'package:temper_core/temper_core.dart' as temper;

void near(String label, double actual, double expected) {
  String result;
  final bool subject = temper.float64Near(actual, expected);
  result = subject == true
      ? '✅'
      : '❌ wanted ${temper.float64ToString(expected)}, was ${temper.float64ToString(actual)}';
  print('$label: $result');
}

late final double _two;

double get two {
  $init();
  return _two;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  var one = 1.0;
  _two = one + one;
  final double half = one / _two;
  near('half.abs()', half.abs(), half);
  near('(-half).abs()', (-half).abs(), half);
  final double three = one + _two;
  near('half.acos()', math.acos(half), math.pi / three);
  final double pi = math.pi;
  final double six = _two * three;
  near('half.asin()', math.asin(half), pi / six);
  final double four = _two * _two;
  near('(-one).atan()', math.atan(-one), -pi / four);
  near('one.atan2(-one)', math.atan2(one, -one), three * pi / four);
  near('(four / three).ceil()', (four / three).ceilToDouble(), _two);
  near('(-four / three).ceil()', (-four / three).ceilToDouble(), -one);
  near('(pi / three).cos()', math.cos(pi / three), half);
  final double e = math.e;
  near('one.cosh()', temper.float64Cosh(one), (e + one / e) / _two);
  near('half.exp() == e.sqrt()', math.exp(half), math.sqrt(e));
  near('half.expm1()', temper.float64Expm1(half), math.sqrt(e) - one);
  near('(four / three).floor()', (four / three).floorToDouble(), one);
  near('(-four / three).floor()', (-four / three).floorToDouble(), -_two);
  near('e.log()', math.log(math.e), one);
  final double five = one + four;
  final double ten = _two * five;
  near('ten.log10()', temper.float64Log10(ten), one);
  near('(e - one).log1p()', temper.float64Log1p(e - one), one);
  final String maxMinCombos = temper.listJoin(
    temper.listOf(<double>[double.nan, one]),
    ', ',
    (double x) => temper.listJoin(
      temper.listOf(<double>[double.nan, _two]),
      ', ',
      (double y) {
        final String pair = temper.listJoin(
          temper.listOf(<double>[math.max(x, y), math.min(x, y)]),
          ', ',
          (double z) => temper.float64ToString(z),
        );
        return '($pair)';
      },
    ),
  );
  print('maxMinCombos: $maxMinCombos');
  final double quarter = half / _two;
  near('2.25 % 2.0', (_two + quarter).remainder(_two), 0.25);
  near('2.25 % -2.0', (_two + quarter).remainder(-_two), 0.25);
  near('-2.25 % 2.0', (-(_two + quarter)).remainder(_two), -0.25);
  near('-2.25 % -2.0', (-(_two + quarter)).remainder(-_two), -0.25);
  near('pi.round()', temper.float64Round(pi), three);
  near('(-pi).round()', temper.float64Round(-pi), -three);
  near('pi.sign()', pi.sign, one);
  near('(-pi).sign()', (-pi).sign, -one);
  final double zero = one - one;
  print('zero.sign(): ${temper.float64ToString(zero.sign)}');
  print('(-zero).sign(): ${temper.float64ToString((-zero).sign)}');
  near('(pi / six).sin()', math.sin(pi / six), half);
  near('one.sinh()', temper.float64Sinh(one), (e - one / e) / _two);
  near('(-pi / four).tan()', math.tan(-pi / four), -one);
  near('(three * pi / four).tan()', math.tan(three * pi / four), -one);
  near(
    'one.tanh()',
    temper.float64Tanh(one),
    (temper.float64Pow(e, 2.0) - 1.0) / (temper.float64Pow(e, 2.0) + 1.0),
  );
  print('one.near(one + 0.1): ${temper.float64Near(one, one + 0.1)}');
  print(
    'one.near(one + 0.25, absTol = 0.25): ${temper.float64Near(one, one + 0.25, null, 0.25)}',
  );
  print(
    'one.near(one + 0.1 + 1e-9, absTol = 0.1): ${temper.float64Near(one, one + 0.1 + 1e-9, null, 0.1)}',
  );
  print(
    'one.near(one - 0.1, absTol = 0.11): ${temper.float64Near(one, one - 0.1, null, 0.11)}',
  );
  print(
    'ten.near(ten + 0.1, absTol = 0.011): ${temper.float64Near(ten, ten + 0.1, null, 0.011)}',
  );
  print(
    'ten.near(ten + 0.1, relTol = 0.011): ${temper.float64Near(ten, ten + 0.1, 0.011)}',
  );
}
