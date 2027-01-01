// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class DeclaredErrorsException extends temper.TemperException {}

final class NotFound extends DeclaredErrorsException {
  final String key;

  NotFound(this.key);

  @override
  String get message => 'not found (key: $key)';
}

/// Throws a [NotFound].
int lookup(String key) {
  if (key == 'a') {
    return 1;
  }
  if (key == 'b') {
    return 2;
  }
  throw NotFound(key);
}

/// Throws a [NotFound].
int sum(String a, String b) {
  final int x = lookup(a);
  final int y = lookup(b);
  return (x + y).toSigned(32);
}

String shown(String a, String b) {
  int total;
  NotFound? caught = null;
  int? held = null;
  try {
    held = sum(a, b);
  } on NotFound catch (failure) {
    caught = failure;
  }
  if (held == null) {
    final NotFound e = caught!;
    return 'no ${e.key}';
  } else {
    total = held;
  }
  return '$total';
}

final class Lookups {
  final int first;
  final int second;

  /// Throws a [NotFound].
  Lookups(String key)
      : first = lookup('a'),
        second = lookup(key);
}

final class Unready {
  final int value;

  /// Throws a [NotFound].
  Unready() : value = lookup('u');
}

String made(String key) {
  Lookups l;
  NotFound? caught = null;
  Lookups? held = null;
  try {
    held = Lookups(key);
  } on NotFound catch (failure) {
    caught = failure;
  }
  if (held == null) {
    final NotFound e = caught!;
    return 'no ${e.key}';
  } else {
    l = held;
  }
  return '${l.first} ${l.second}';
}

sealed class SignException extends temper.TemperException {}

final class EmptyText extends SignException {
  @override
  String get message => 'empty text';
}

final class BadSign extends SignException {
  final String text;

  BadSign(this.text);

  @override
  String get message => 'bad sign (text: $text)';
}

/// Throws a [BadSign].
int sign(String text) {
  if (text == '+') {
    return 1;
  } else if (text == '-') {
    return -1;
  } else {
    throw BadSign(text);
  }
}

/// Throws a [SignException].
int parseSign(String text) {
  if (text == '') {
    throw EmptyText();
  }
  return sign(text);
}

String describe(SignException e) {
  if (e is EmptyText) {
    return 'empty';
  } else if (e is BadSign) {
    return 'bad sign ${e.text}';
  } else {
    temper.panic();
  }
}

/// Throws a [NotFound].
int rethrown(NotFound p) {
  throw p;
}

final class ConfigException extends DeclaredErrorsException {
  final String setting;

  ConfigException(this.setting);

  @override
  String get message => 'config error (setting: $setting)';
}

/// Throws a [ConfigException].
int setting(String name) {
  try {
    return lookup(name);
  } on NotFound catch (e) {
    throw temper.withCause(ConfigException('$name: missing ${e.key}'), e);
  }
}

typedef Step = int Function(int x);
typedef Stepper = int Function(Step f);

/// Throws a [NotFound].
Stepper stepper(String key) {
  lookup(key);
  return (Step f) => f(10);
}

int once(Step f) => f(1);

int twice(int x) => temper.int32Mul(x, 2);

String pair(String a, String b) {
  try {
    final int x = lookup(a);
    int y;
    try {
      y = lookup(b);
    } on NotFound {
      y = 0;
    }
    return '$x+$y';
  } on NotFound catch (e) {
    return 'outer ${e.key}';
  }
}

/// Throws a [temper.CoreException].
int parsedAt(Map<String, String> m, String key) {
  final String text = temper.mapGet(m, key);
  return temper.stringToInt32(text);
}

String parsedOr(Map<String, String> m, String key) {
  try {
    return '${parsedAt(m, key)}';
  } on temper.CoreException catch (e) {
    return e is temper.MissingKey ? 'missing' : 'bad';
  }
}

final class Retry extends DeclaredErrorsException {
  final int status;
  final bool again;

  Retry(this.status, this.again);

  @override
  String get message => 'retry (status: $status, again: $again)';
}

final class Range extends DeclaredErrorsException {
  final int low;
  final double high;
  final String _secret;
  final String? note;

  Range(this.low, this.high, String secret)
      : _secret = secret,
        note = null;

  bool get hasSecret => !_secret.isEmpty;

  @override
  String get message {
    return 'range (low: $low, high: ${temper.float64ToString(high)}, note: ${note == null ? 'null' : note!})';
  }
}

final class Wrapped extends DeclaredErrorsException {
  final NotFound inner;
  final DeclaredErrorsException any;
  final DeclaredErrorsException? maybe;
  final List<int> all;

  Wrapped(this.inner, this.any, this.maybe, this.all);

  @override
  String get message {
    return 'wrapped (inner: NotFound, any: ${any is NotFound ? 'NotFound' : any is ConfigException ? 'ConfigError' : any is Retry ? 'Retry' : any is Range ? 'Range' : any is Wrapped ? 'Wrapped' : any is Unexpected ? 'Unexpected' : any is Labeled ? 'Labeled' : any is Detailed ? 'Detailed' : 'DeclaredErrorsError'}, maybe: ${maybe == null ? 'null' : maybe! is NotFound ? 'NotFound' : maybe! is ConfigException ? 'ConfigError' : maybe! is Retry ? 'Retry' : maybe! is Range ? 'Range' : maybe! is Wrapped ? 'Wrapped' : maybe! is Unexpected ? 'Unexpected' : maybe! is Labeled ? 'Labeled' : maybe! is Detailed ? 'Detailed' : 'DeclaredErrorsError'}, all: List)';
  }
}

sealed class SyntaxProblem extends DeclaredErrorsException {}

final class Unexpected extends SyntaxProblem {
  final int offset;
  final String message;

  Unexpected(this.offset, this.message);
}

final class Labeled extends DeclaredErrorsException {
  final int code;

  Labeled(this.code);

  @override
  String toString() => 'labeled $code';

  @override
  String get message => 'labeled (code: $code)';
}

/// Throws a [NotFound].
String joined(List<String> keys) {
  String add(int i) {
    if (i >= keys.length) {
      return '';
    }
    return '${lookup(temper.listGet(keys, i))}${add((i + 1).toSigned(32))}';
  }
  return add(0);
}

/// Throws a [NotFound].
String parity(int n, String key) {
  late final int Function(int) even;
  late final int Function(int) odd;
  even = (int k) {
    if (k == 0) {
      return lookup(key);
    } else {
      return odd((k - 1).toSigned(32));
    }
  };
  odd = (int k2) {
    if (k2 == 0) {
      return (-lookup(key)).toSigned(32);
    } else {
      return even((k2 - 1).toSigned(32));
    }
  };
  final List<int> both =
      temper.listMap(temper.listOf(<int>[n, (n + 1).toSigned(32)]), even);
  return '${temper.listGet(both, 0)},${temper.listGet(both, 1)}';
}

final class Keyed {
  final String key;

  const Keyed(this.key);

  /// Throws a [NotFound].
  int deep(int n) {
    late final int Function(int) down;
    late final int Function(int) up;
    down = (int k) {
      if (k <= 0) {
        return lookup(key);
      } else {
        return (up((k - 1).toSigned(32)) + 1).toSigned(32);
      }
    };
    up = (int k2) => down((k2 - 1).toSigned(32));
    return down(n);
  }
}

String parityOf(String key) {
  try {
    return parity(3, key);
  } on NotFound catch (e) {
    return 'no ${e.key}';
  }
}

final class Detailed extends DeclaredErrorsException {
  final int data;
  final String source;
  final String stackTrace;
  final String helpLink;

  Detailed(this.data, this.source, this.stackTrace, this.helpLink);

  String getCause() => '$source:$data';

  @override
  String get message {
    return 'detailed (data: $data, source: $source, stackTrace: $stackTrace, helpLink: $helpLink)';
  }
}

/// Throws a [Detailed].
int detailed() {
  throw Detailed(4, 'src', 'trace', 'help');
}

/// Throws a [NotFound].
int noted(String key) {
  print('looking up $key');
  return lookup(key);
}

late final temper.PromiseBuilder<int> _ready;

temper.PromiseBuilder<int> get ready {
  $init();
  return _ready;
}

late final temper.PromiseBuilder<int> _later;

temper.PromiseBuilder<int> get later {
  $init();
  return _later;
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  int found;
  try {
    found = lookup('a');
  } on NotFound {
    found = -1;
  }
  int missing;
  try {
    missing = lookup('z');
  } on NotFound {
    missing = -1;
  }
  print('$found $missing');
  int n;
  try {
    n = lookup('q');
  } on NotFound catch (e) {
    print('not found: ${e.key}');
    n = 0;
  }
  int m;
  try {
    m = lookup('b');
  } on NotFound {
    m = -1;
  }
  print('$n $m');
  print('${shown('a', 'b')} ${shown('a', 'x')} ${shown('y', 'z')}');
  int unready;
  int? subject;
  Unready? subject2;
  try {
    subject2 = Unready();
  } on NotFound catch (e2) {
    print('unready: no ${e2.key}');
    subject2 = null;
  }
  subject = subject2 == null ? null : subject2.value;
  unready = subject == null ? -1 : subject;
  print('${made('b')}, ${made('x')}, $unready');
  final List<String> list = const <String>['+', '-', '', 'x'];
  final int length = list.length;
  var i = 0;
  while (i < length) {
    final String t = temper.listGet(list, i);
    i = (i + 1).toSigned(32);
    int s;
    SignException? caught = null;
    int? held = null;
    try {
      held = parseSign(t);
    } on SignException catch (failure) {
      caught = failure;
    }
    if (held == null) {
      final SignException e3 = caught!;
      print(describe(e3));
      continue;
    } else {
      s = held;
    }
    print('$s');
  }
  int code;
  try {
    code = parseSign('?');
  } on SignException catch (e4) {
    code = e4 is EmptyText ? 0 : e4 is BadSign ? 9 : temper.panic();
  }
  print('$code');
  var kept = NotFound('none');
  int v;
  try {
    v = lookup('k');
  } on NotFound catch (e5) {
    kept = e5;
    v = -1;
  }
  final List<NotFound> problems =
      temper.listOf(<NotFound>[NotFound('x'), kept]);
  print('$v ${temper.listJoin(problems, ',', (NotFound p) => p.key)}');
  int w;
  try {
    w = rethrown(kept);
  } on NotFound catch (e6) {
    print('again ${e6.key}');
    w = 0;
  }
  int port;
  try {
    port = setting('port');
  } on ConfigException catch (e7) {
    print(e7.setting);
    port = -1;
  }
  int first;
  try {
    first = setting('a');
  } on ConfigException {
    first = -1;
  }
  print('$port $first');
  Stepper t1;
  try {
    t1 = stepper('z');
  } on NotFound {
    t1 = once;
  }
  final int called = t1((int x) => (x + 1).toSigned(32));
  Stepper t3;
  try {
    t3 = stepper('a');
  } on NotFound {
    t3 = once;
  }
  final int calledOrElse = t3((int x) => (x + 1).toSigned(32));
  String t4;
  try {
    t4 = '${lookup('z')}';
  } on NotFound {
    t4 = '';
  }
  final bool empty = t4.isEmpty;
  int t5;
  try {
    t5 = lookup('z');
  } on NotFound {
    t5 = 4;
  }
  final int argued = twice(t5);
  int t6;
  try {
    t6 = lookup('b');
  } on NotFound {
    t6 = 0;
  }
  int t7;
  try {
    t7 = lookup('z');
  } on NotFound {
    t7 = 5;
  }
  final int summed = (t6 + t7).toSigned(32);
  final string = '$called $calledOrElse $empty $argued $summed <';
  String t8;
  try {
    t8 = '${lookup('z')}';
  } on NotFound catch (e8) {
    t8 = e8.key;
  }
  print('$string$t8>');
  print('${pair('a', 'z')} ${pair('z', 'a')}');
  var total = 0;
  final List<String> list2 = const <String>['a', 'b', 'c', 'a'];
  final int length2 = list2.length;
  var i2 = 0;
  while (i2 < length2) {
    final String k = temper.listGet(list2, i2);
    i2 = (i2 + 1).toSigned(32);
    final int int32 = total;
    int t2;
    int? held2 = null;
    try {
      held2 = lookup(k);
    } on NotFound {
    }
    if (held2 == null) {
      break;
    } else {
      t2 = held2;
    }
    total = (int32 + t2).toSigned(32);
  }
  print('$total');
  final Map<String, String> digits = temper.mapOf<String, String>(
    temper.listOf(
      <MapEntry<String, String>>[
        MapEntry<String, String>('a', '12'),
        MapEntry<String, String>('b', 'x'),
      ],
    ),
  );
  print(
    '${parsedOr(digits, 'a')} ${parsedOr(digits, 'b')} ${parsedOr(digits, 'c')}',
  );
  print(temper.errorMessage(Retry(503, true)));
  final range = Range(1, 3.0, 's');
  print('${temper.errorMessage(range)}, secret ${range.hasSecret}');
  final wrapped =
      Wrapped(NotFound('z'), Retry(1, false), NotFound('y'), const <int>[1]);
  print(
    '${temper.errorMessage(wrapped)}, of ${wrapped.inner.key} ${wrapped.all.length}',
  );
  final unexpected = Unexpected(4, 'unexpected `)`');
  final DeclaredErrorsException problem = unexpected;
  final Exception anyError = unexpected;
  print(
    '${unexpected.message} at ${unexpected.offset}; ${temper.errorMessage(problem)}; ${temper.errorMessage(anyError)}',
  );
  final labeled = Labeled(7);
  final DeclaredErrorsException labeledError = labeled;
  print(
    '${temper.errorMessage(labeled)}; ${temper.errorMessage(labeledError)}; ${labeled.toString()}; ${labeled.toString()}',
  );
  String t9;
  try {
    t9 = joined(const <String>['a', 'b', 'a']);
  } on NotFound {
    t9 = '?';
  }
  String t10;
  try {
    t10 = joined(const <String>['a', 'q']);
  } on NotFound catch (e9) {
    t10 = 'no ${e9.key}';
  }
  print('$t9 $t10');
  final string2 = '${parityOf('b')} ${parityOf('p')} ';
  int t11;
  try {
    t11 = Keyed('a').deep(4);
  } on NotFound {
    t11 = -1;
  }
  final value1 = '$string2$t11 ';
  int t12;
  try {
    t12 = Keyed('k').deep(4);
  } on NotFound {
    t12 = -1;
  }
  print('$value1$t12');
  int details;
  try {
    details = detailed();
  } on Detailed catch (e10) {
    print(
      '${e10.data} ${e10.source} ${e10.stackTrace} ${e10.helpLink} ${e10.getCause()}',
    );
    details = 0;
  }
  try {
    noted('z');
  } on NotFound {
  }
  try {
    noted('a');
  } on NotFound catch (e11) {
    print('missing ${e11.key}');
  }
  try {
    noted('y');
  } on NotFound catch (e12) {
    print('missing ${e12.key}');
  }
  _ready = temper.PromiseBuilder<int>();
  _later = temper.PromiseBuilder<int>();
  temper.launch(() async {
    int before;
    try {
      before = lookup('x');
    } on NotFound {
      before = -2;
    }
    try {
      noted('w');
    } on NotFound {
    }
    int r;
    try {
      r = await temper.settled(_ready.promise);
    } on temper.BrokenPromise {
      r = -3;
    }
    int m;
    try {
      m = lookup('v');
    } on NotFound {
      m = -2;
    }
    int c;
    try {
      c = lookup('u');
    } on NotFound catch (e) {
      print('async missing ${e.key}');
      c = -1;
    }
    try {
      noted('t');
    } on NotFound {
    }
    try {
      noted('s');
    } on NotFound catch (e2) {
      print('async missing ${e2.key}');
    }
    print('async $before $r $m $c');
    int around;
    try {
      final int a = await temper.settled(_ready.promise);
      around = lookup('r$a');
    } on Exception catch (e3) {
      if (e3 is! temper.CoreException && e3 is! DeclaredErrorsException) {
        rethrow;
      }
      if (e3 is NotFound) {
        print('around missing ${e3.key}');
      } else {
        print('around other');
      }
      around = -1;
    }
    int waited;
    try {
      waited = lookup('q');
    } on NotFound catch (e4) {
      print('waiting, missing ${e4.key}');
      try {
        waited = await temper.settled(_later.promise);
      } on temper.BrokenPromise {
        waited = -9;
      }
    }
    print('async $around $waited');
  });
  _ready.complete(5);
  _later.complete(7);
}
