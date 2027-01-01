// ignore_for_file: dead_code, unnecessary_cast, unnecessary_non_null_assertion, unnecessary_null_comparison, unnecessary_type_check, unused_element, unused_field, unused_local_variable

import 'package:temper_core/temper_core.dart' as temper;

import '_connected.dart' as connected;

sealed class HostDeclaredErrorsException extends temper.TemperException {}

final class NotFound extends HostDeclaredErrorsException {
  final String key;

  NotFound(this.key);

  @override
  String get message => 'not found (key: $key)';
}

/// Throws a [NotFound].
int hostLookup(String key) {
  $init();
  return connected.hostLookup(key);
}

final class Expired extends HostDeclaredErrorsException {
  final int days;

  Expired(this.days);

  @override
  String get message => 'expired $days days ago';
}

/// Throws a [Expired].
void check(int days) {
  if (days > 0) {
    throw Expired(days);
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
  print('before');
  check(0);
  check(3);
  print('after');
}
