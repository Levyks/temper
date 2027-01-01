// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'helpers.dart' as helpers;

late int _calls;

int get calls {
  $init();
  return _calls;
}

set calls(int value) {
  $init();
  _calls = value;
}

int next() {
  calls = (calls + 1).toSigned(32);
  return calls;
}

String range(int start, [int? end, int? step]) {
  end ??= (start + 10).toSigned(32);
  step ??= next();
  return '$start..$end by $step';
}

String tag(String text, [String? mark]) {
  if (mark == null) {
    return text;
  } else {
    return '$mark$text';
  }
}

String named([String? name]) {
  name ??= 'nobody';
  if (name == null) {
    return 'null';
  } else {
    return name;
  }
}

final class Greeter {
  final String greeting;
  final String punct;

  const Greeter([String? greeting, String? punct])
      : greeting = greeting ?? 'Hello',
        punct = punct ?? '!';

  String greet([String? name, int? times]) {
    name ??= 'world';
    times ??= 1;
    var out = '';
    var i = 0;
    while (i < times) {
      out = '$out$greeting, $name$punct';
      i = (i + 1).toSigned(32);
    }
    return out;
  }

  static String shout(String text, [String? mark]) {
    mark ??= '!';
    return '$text$mark$mark';
  }
}

final class Counter {
  int count;

  Counter([int? start]) : count = start ?? 10;

  int add([int? by]) {
    by ??= 1;
    count = (count + by).toSigned(32);
    return count;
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
  _calls = 0;
  print(range(1));
  print(range(1, 5));
  print(range(1, 5, 3));
  print(range(2, null, 7));
  print('calls $_calls');
  print(tag('plain'));
  print(tag('marked', '#'));
  print(named());
  print(named(null));
  print(named('Ada'));
  print(Greeter().greet());
  print(Greeter('Hi').greet('you', 2));
  print(Greeter(null, '?').greet(null, 2));
  print(Greeter.shout('hey'));
  final counter = Counter();
  counter.add();
  print('count ${counter.add(5)} ${Counter(1).add()}');
  print(helpers.wrap('a'));
  print(helpers.wrap('b', '<'));
  print(helpers.wrap('c', '<', '>'));
  final pad = helpers.Pad();
  print(pad.apply('x'));
  print(helpers.Pad(0, 3).apply('y', '-'));
}
