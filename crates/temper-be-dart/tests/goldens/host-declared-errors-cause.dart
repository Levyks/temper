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

final class LookupFailed extends HostDeclaredErrorsException {
  final String name;

  LookupFailed(this.name);

  @override
  String get message => 'lookup failed (name: $name)';
}

/// Throws a [LookupFailed].
int setting(String name) {
  try {
    return hostLookup(name);
  } on NotFound catch (failure) {
    throw temper.withCause(LookupFailed(name), failure);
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
  setting('port');
  print('after');
}
