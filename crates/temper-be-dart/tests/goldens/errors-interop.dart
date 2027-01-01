// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

sealed class ErrorsInteropException extends temper.TemperException {}

final class NotFound extends ErrorsInteropException {
  final String key;

  NotFound(this.key);

  @override
  String get message => 'not found (key: $key)';
}

sealed class SignException extends ErrorsInteropException {}

final class BadSign extends SignException {
  final String text;

  BadSign(this.text);

  @override
  String toString() => 'BadSign($text)';

  @override
  String get message => 'bad sign (text: $text)';
}

final class EmptyText extends SignException {
  @override
  String get message => 'no text';

  @override
  String toString() => 'EmptyText()';
}

final class LookupFailed extends ErrorsInteropException {
  final String name;

  LookupFailed(this.name);

  @override
  String get message => 'lookup failed (name: $name)';
}

/// Throws a [NotFound].
int lookup(String key) {
  $init();
  if (key == 'a') {
    return 1;
  }
  throw NotFound(key);
}

/// Throws a [SignException].
int sign(String text) {
  $init();
  if (text == '+') {
    return 1;
  } else if (text == '-') {
    return -1;
  } else if (text == '') {
    throw EmptyText();
  } else {
    throw BadSign(text);
  }
}

/// Throws a [LookupFailed].
int setting(String name) {
  $init();
  try {
    return lookup(name);
  } on NotFound catch (failure) {
    throw temper.withCause(LookupFailed(name), failure);
  }
}

/// Throws a [LookupFailed].
int madeBefore(String name) {
  $init();
  final failure = LookupFailed(name);
  try {
    return lookup(name);
  } on NotFound {
    throw failure;
  }
}

/// Throws a [LookupFailed].
int thrownAgain(String name) {
  $init();
  try {
    return setting(name);
  } on LookupFailed catch (e, trace1) {
    try {
      return lookup('q');
    } on NotFound {
      Error.throwWithStackTrace(e, trace1);
    }
  }
}

/// Throws a [NotFound].
int risky(int n) {
  $init();
  if (n > 1) {
    temper.panic();
  }
  return lookup('a');
}

String explained(String name) {
  $init();
  try {
    return '${setting(name)}';
  } on LookupFailed catch (e) {
    final Exception? cause = temper.errorCause(e);
    final String why = cause != null ? temper.errorMessage(cause) : 'nothing';
    return '${temper.errorMessage(e)} for ${e.name}, from $why';
  }
}

String signMessage(String text) {
  $init();
  try {
    return '${sign(text)}';
  } on SignException catch (e) {
    return temper.errorMessage(e);
  }
}

String earlyCause(String name) {
  $init();
  try {
    return '${madeBefore(name)}';
  } on LookupFailed catch (e) {
    final Exception? cause = temper.errorCause(e);
    return cause != null ? temper.errorMessage(cause) : 'nothing';
  }
}

String signName(SignException e) {
  $init();
  if (e is BadSign) {
    return 'bad sign';
  } else if (e is EmptyText) {
    return 'empty text';
  } else {
    temper.panic();
  }
}

int mixed(String key, String text) {
  $init();
  try {
    return (lookup(key) + temper.int32Div(10, sign(text))).toSigned(32);
  } on ErrorsInteropException {
    return -1;
  }
}

String firstSign(List<String> texts) {
  $init();
  final int length = texts.length;
  var i = 0;
  while (i < length) {
    final String t = temper.listGet(texts, i);
    i = (i + 1).toSigned(32);
    int s;
    SignException? caught = null;
    int? held = null;
    try {
      held = sign(t);
    } on SignException catch (failure) {
      caught = failure;
    }
    if (held == null) {
      final SignException e = caught!;
      if (e is BadSign) {
        return 'bad ${e.text}';
      }
      continue;
    } else {
      s = held;
    }
    return '$s';
  }
  return 'none';
}

String firstMissing(List<String> keys) {
  $init();
  final int length = keys.length;
  var i = 0;
  while (i < length) {
    final String k = temper.listGet(keys, i);
    i = (i + 1).toSigned(32);
    int n;
    NotFound? caught = null;
    int? held = null;
    try {
      held = lookup(k);
    } on NotFound catch (failure) {
      caught = failure;
    }
    if (held == null) {
      final NotFound e = caught!;
      return e.key;
    } else {
      n = held;
    }
    if (n < 0) {
      break;
    }
  }
  return 'none';
}

bool _started = false;

/// Runs this module's top-level code, once, after that of the modules
/// it imports.
void $init() {
  if (_started) {
    return;
  }
  _started = true;
  print('${lookup('a')} ${sign('-')} ${setting('a')}');
  print('${mixed('a', '')} ${mixed('z', '+')} ${mixed('a', '-')}');
  print('${explained('port')}; ${explained('a')}; ${signMessage('x')}');
  print(
    '${earlyCause('soon')}; ${firstMissing(const <String>['a', 'b', 'c'])} ${firstMissing(const <String>['a'])}',
  );
  print(
    '${firstSign(const <String>['', '+'])} ${firstSign(const <String>['', '?'])} ${firstSign(const <String>[])}',
  );
}
